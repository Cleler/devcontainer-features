#!/usr/bin/env python3
"""Merges the changes of an official feature (between two of its versions) into our copy of it.

usage: sync.py <tracking-json-before> <tracking-json-after>

The two files are utils/official-versions/.devcontainer/devcontainer.json before and after the Dependabot bump. For every feature
whose version changed (ghcr.io/<owner>/<repo>/<id>:<old> -> <new>) the files of the official feature at the tag
feature_<id>_<old> (the base), at feature_<id>_<new> and ours are merged three ways:

  - src/<id>/ and test/<id>/ (the Markdown files are left alone: NOTES.md is ours, README.md is generated);
  - the JSON files (devcontainer-feature.json, scenarios.json) key by key (our copies are reordered, and 'id', 'version',
    'documentationURL' and 'licenseURL' of devcontainer-feature.json are ours); the other files with `git merge-file`.

Nothing is written when a file conflicts (exit code 2): the report says which ones. Otherwise the merged files are
written in the working tree, and these files are written next to the script's working directory:

  official-versions-report.md    what happened, for a comment on the PR
  official-versions-commit.txt   the message of the commit (see 'Commit messages' in AGENTS.md); absent when nothing changed
"""
import json
import os
import re
import subprocess
import sys
import tempfile

IGNORED_KEYS = {"id", "version", "documentationURL", "licenseURL"}
MISSING = object()


def run(*cmd, cwd=None, check=True):
    return subprocess.run(cmd, cwd=cwd, check=check, capture_output=True)


def jmerge(b, o, t, path, conflicts):
    """Three-way merge of JSON values, ours (o) winning where nothing changed in the official version."""
    if o == t or t == b:
        return o
    if o == b:
        return t
    if isinstance(o, dict) and isinstance(t, dict):
        b = b if isinstance(b, dict) else {}
        out = {}
        for k in list(o) + [k for k in t if k not in o]:
            v = jmerge(b.get(k, MISSING), o.get(k, MISSING), t.get(k, MISSING), f"{path}.{k}", conflicts)
            if v is not MISSING:
                out[k] = v
        return out
    conflicts.append(path)
    return o


def merge_text(base, ours, theirs):
    """git merge-file: (merged bytes, number of conflicts)."""
    with tempfile.TemporaryDirectory() as d:
        paths = []
        for name, content in (("ours", ours), ("base", base), ("theirs", theirs)):
            p = os.path.join(d, name)
            open(p, "wb").write(content)
            paths.append(p)
        r = run("git", "merge-file", "-p", *paths, check=False)
        if r.returncode < 0 or r.returncode > 127:
            raise RuntimeError(r.stderr.decode())
        return r.stdout, r.returncode


class Official:
    def __init__(self, owner, repo, id_, old, new):
        self.id, self.old, self.new = id_, f"feature_{id_}_{old}", f"feature_{id_}_{new}"
        self.slug = f"{owner}/{repo}"
        self.dir = tempfile.mkdtemp()
        run("git", "init", "-q", self.dir)
        run("git", "fetch", "-q", "--no-tags", "--filter=blob:none", f"https://github.com/{self.slug}.git",
            f"refs/tags/{self.old}:refs/tags/{self.old}", f"refs/tags/{self.new}:refs/tags/{self.new}", cwd=self.dir)

    def show(self, tag, path):
        r = run("git", "show", f"{tag}:{path}", cwd=self.dir, check=False)
        return r.stdout if r.returncode == 0 else None

    def files(self, tag, prefixes):
        out = run("git", "ls-tree", "-r", "--name-only", tag, "--", *prefixes, cwd=self.dir, check=False).stdout
        return set(out.decode().split("\n")) - {""}

    def log(self, prefixes):
        out = run("git", "log", "--no-merges", "--format=%s", f"{self.old}..{self.new}", "--", *prefixes, cwd=self.dir).stdout
        return [s for s in out.decode().split("\n") if s]


def sync_feature(ref, old, new):
    owner, repo, id_ = re.fullmatch(r"ghcr\.io/([^/]+)/([^/]+)/([^/]+)", ref).groups()
    up = Official(owner, repo, id_, old, new)
    prefixes = [f"src/{id_}", f"test/{id_}"]

    paths = up.files(up.old, prefixes) | up.files(up.new, prefixes)
    for prefix in prefixes:
        for root, _, names in os.walk(prefix):
            paths |= {os.path.join(root, n) for n in names}
    paths = sorted(p for p in paths if not p.endswith(".md"))

    writes, deletes, skipped, conflicts = {}, [], [], []
    for p in paths:
        b, t = up.show(up.old, p), up.show(up.new, p)
        o = open(p, "rb").read() if os.path.exists(p) else None
        if t == b:
            continue  # unchanged in the official version
        if o is None and b is None:
            writes[p] = t  # added in the official version
        elif o is None:
            skipped.append(p)  # we don't have it (not copied or removed on purpose): left alone
        elif t is None:
            if o == b:
                deletes.append(p)
            else:
                conflicts.append(f"`{p}`: removed in the official version but modified in our copy")
        elif o == b:
            writes[p] = t
        elif p.endswith(".json"):
            jc = []
            ignored = IGNORED_KEYS if p == f"src/{id_}/devcontainer-feature.json" else set()
            clean = lambda d: {k: v for k, v in d.items() if k not in ignored}
            merged = jmerge(clean(json.loads(b)), json.loads(o), clean(json.loads(t)), "", jc)
            if jc:
                conflicts.append(f"`{p}`: {', '.join(f'`{c.lstrip(chr(46))}`' for c in jc)} changed on both sides")
            elif merged != json.loads(o):
                writes[p] = (json.dumps(merged, indent=4, ensure_ascii=False) + "\n").encode()
        elif b is None:
            if o != t:
                conflicts.append(f"`{p}`: added on both sides, differently")
        else:
            merged, n = merge_text(b, o, t)
            if n:
                conflicts.append(f"`{p}`: {n} conflicting block(s)")
            elif merged != o:
                writes[p] = merged
    notes = [f"{len(skipped)} file(s) changed in the official version are not in our copy (not copied or removed on purpose): left alone"] if skipped else []
    return up, writes, deletes, notes, conflicts


def main(before_path, after_path):
    features = lambda p: json.load(open(p)).get("features", {})
    before, after = {}, {}
    for key, store in ((features(before_path), before), (features(after_path), after)):
        for ref in key:
            name, _, version = ref.rpartition(":")
            store[name] = version
    bumps = [(r, before[r], v) for r, v in after.items() if r in before and before[r] != v]

    report, commit, conflicted, changed_ids = [], [], False, []
    for ref, old, new in bumps:
        up, writes, deletes, notes, conflicts = sync_feature(ref, old, new)
        report.append(f"### `{up.id}` {old} -> {new} ([{up.slug}](https://github.com/{up.slug}))\n")
        if conflicts:
            conflicted = True
            report.append("**Conflicts: nothing was written for this feature.** Merge it by hand:\n")
            report += [f"- {c}" for c in conflicts]
        elif writes or deletes:
            report.append("Merged into our copy:\n")
            report += [f"- `{p}`" for p in sorted(writes)] + [f"- `{p}` (deleted)" for p in sorted(deletes)]
            for p, content in writes.items():
                open(p, "wb").write(content)
            for p in deletes:
                os.remove(p)
            changed_ids.append(up.id)
            commit.append((up, sorted(writes) + deletes))
        else:
            report.append("Nothing to change: our copy already contains these official changes.")
        report += [f"- {n}" for n in notes]
        subjects = up.log([f"src/{up.id}", f"test/{up.id}"])
        if subjects:
            report.append("\nOfficial commits:\n")
            report += [f"- {s}" for s in subjects]
        report.append("")
    if not bumps:
        report.append("No feature of the tracking file changed version.")
    open("official-versions-report.md", "w").write("\n".join(report) + "\n")

    if commit and not conflicted:
        ids = ", ".join(u.id for u, _ in commit)
        versions = ", ".join(u.new.rsplit("_", 1)[1] for u, _ in commit)
        parts = [f"Sync {ids} with official version {versions}"]
        parts.append("\n".join(f"Merge the changes of {u.slug} between {u.old} and {u.new} into src/{u.id} and test/{u.id}: "
                               + ", ".join(f.split("/", 2)[-1] for f in fs) + "." for u, fs in commit))
        subjects = [f"* {s}" for u, _ in commit for s in u.log([f"src/{u.id}", f"test/{u.id}"])]
        if subjects:
            parts.append("Official commits:\n" + "\n".join(subjects))
        open("official-versions-commit.txt", "w").write("\n\n".join(parts) + "\n")
    elif os.path.exists("official-versions-commit.txt"):
        os.remove("official-versions-commit.txt")
    print(open("official-versions-report.md").read())
    return 2 if conflicted else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2]))
