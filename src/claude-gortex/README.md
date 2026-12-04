
# Claude Gortex (claude-gortex)

Gortex (code knowledge graph, MCP server) for Claude Code (CLI and VS Code extension): the daemon runs in its own container on the host's Docker, the project is wired to Claude Code automatically

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/claude-gortex:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Gortex release to run in the daemon container ('latest' or a tag such as v0.64.12). | string | latest |
| autoInit | Run 'gortex init' in the project when its .mcp.json does not declare gortex yet (writes .mcp.json, .claude/settings*.json, skills, AGENTS.md and CLAUDE.md). | boolean | true |
| agents | Agents configured by 'gortex init' (comma-separated, as the --agents flag of Gortex). | string | claude-code |
| hookMode | Posture of the Claude Code hooks: 'deny' redirects Grep/Glob/Read of indexed source to Gortex, 'enrich' never denies and appends graph context after the tool. Applies to 'gortex init' only: with the plugin (option 'plugin'), the hooks are the ones of the plugin. | string | deny |
| plugin | Wire Claude Code with the Gortex plugin (claude plugin install gortex@gortex: MCP server, skills, sub-agents and hooks, in the shared Claude Code config) instead of 'gortex init' in each project. 'gortex init' then only configures the other agents of 'agents'. | boolean | true |
| instructionsProfile | Instruction profile of Gortex ('gortex instructions switch'): the guidance and the tools served to the agents ('full': the whole dev-cycle surface, eager). It is global to the daemon, so shared by all the devcontainers; it is switched at the start of the devcontainer when it is not the active one, and applies to the new Claude Code sessions. Empty leaves it as it is. | string | full |
| rules | Write .claude/rules/gortex.md in the project, telling Claude Code to go through Gortex whenever it can serve the step. A file that already exists is never touched. | boolean | true |

# Gortex for Claude Code

[Gortex](https://github.com/zzet/gortex) indexes the code of a project into a knowledge graph and serves it to Claude
Code as an MCP server (plus hooks that steer the agent towards it). This feature runs the Gortex **daemon in its own
container on the host's Docker**, shared by all your devcontainers (like a CloudBeaver) and wires the project to Claude Code, for the
CLI and for the VS Code extension alike. Nothing of Gortex is installed in the devcontainer except a small `gortex`
command that forwards to the daemon container.

## Requirements

> [!WARNING]
> The feature depends on [`docker-outside-of-docker`](../docker-outside-of-docker) (the host's Docker socket) and on
> [`claude`](../claude) (which expects a **non-root user named `vscode`, with `sudo`**, and has its own host prerequisite:
> see its README).

- The workspace of the devcontainer must be a **bind mount or a volume** (the default of Dev Containers); the daemon
  container mounts the same one. The workspace is not available in a devcontainer that copies it into the image.
- The Docker host must reach `github.com` the first time (the image of the daemon downloads the release of Gortex), and
  the daemon downloads its embedding model (about 90 MB) at the first run.

## How it works

There is **one daemon for all the devcontainers** of the Docker host, so one global Gortex config (`~/.gortex` of the
daemon, kept in the volume `gortex-data`: `config.yaml`, with the repositories it tracks, and the indexes), and, in
each project, its own `.gortex.yaml`: this is the two-tier configuration of Gortex (the global one wins for the
workspace of a repository). Several devcontainers can use the daemon at the same time (one session each).

At each start of the devcontainer (`postStartCommand`, from the workspace folder), `start.sh`:

1. finds the **host path** of the workspace, from the mounts of the devcontainer itself (`docker inspect`);
2. builds, once, the image `claude-gortex:<version>` on the host (Alpine + the Gortex release, a Dockerfile of the
   feature, nothing to install on the host);
3. makes sure the container `gortex` (restart policy `unless-stopped`, run as the uid/gid of the devcontainer user)
   runs with this workspace mounted **at the same path** as in the devcontainer. The mounts of a container are fixed at
   its creation, so when a project is not known yet the container is **recreated with the mounts of all the projects it
   already served** (they are kept in its label `claude-gortex.mounts`): the sessions of the other devcontainers are cut
   for a few seconds. The index and the config are in the volume, so nothing is lost;
4. tracks the workspace in the daemon (`gortex track`, which records it in the global `config.yaml`);
5. wires Claude Code with **the Gortex plugin** (`plugin`, on by default): `claude plugin marketplace add
   gortexhq/claude-plugin` then `claude plugin install gortex@gortex`, once (both are idempotent, and a failure only
   logs a warning). The plugin brings the MCP server, the 21 skills (`/gortex:explore`, `/gortex:impact`…), the two
   sub-agents (`gortex-search`, `gortex-impact`) and the hooks, in the Claude Code config (`CLAUDE_CONFIG_DIR`, shared
   by your devcontainers): nothing is written in the project;
6. if the other agents of `agents` are to be configured (`autoInit`), runs `gortex init --yes --agents=<them>
   --agents-skip claude-code` when `.mcp.json` does not declare gortex yet. Claude Code is skipped so that it is not
   registered twice (by the plugin and by `init`). With `agents` set to its default (`claude-code`) there is nothing left
   to do and `init` does not run;
7. switches the **instruction profile** of Gortex to `instructionsProfile` (`full` by default) with `gortex instructions
   switch`, unless it is already the active one (marked `*` in `gortex instructions list`). The profile sets the guidance
   and the tools that Gortex serves to the agents; `full` serves the whole dev-cycle surface eagerly. It applies to the
   **new** Claude Code sessions. Empty leaves the profile as it is;
8. writes `.claude/rules/gortex.md` in the project (`rules`, on by default), a rule telling Claude Code to go through
   Gortex whenever it can serve the step (the Gortex tools instead of `Read`, `Grep`, `Glob` or a shell `grep`, `cat`,
   `head`, `sed -n`…). A file that already exists is never touched: edit it, or delete it to have it written again.

With `plugin: false`, steps 5 and 6 are replaced by the former behavior: `gortex init --yes --agents=<agents>` writes in
the project `.mcp.json`, `.claude/settings.json`, `.claude/settings.local.json` (hooks), the generated skills,
`AGENTS.md` and `CLAUDE.md` (it never touches a project that already declares gortex), and the server is approved in
`.claude/settings.local.json` (`enabledMcpjsonServers`), so Claude Code does not ask.

A project initialized by an earlier version of this feature (or by hand) already has its own `.mcp.json` and hooks: with
the plugin they would be registered twice. Remove the `gortex` server of its `.mcp.json` and the `gortex hook` entries
of its `.claude/settings.local.json`, or set `plugin: false`. The tools of the plugin are named
`mcp__plugin_gortex_gortex__*` (`mcp__gortex__*` for a `.mcp.json` server): adapt the permissions of the project.

Everything Gortex generates calls `gortex` (`gortex mcp` in the MCP config, `gortex hook` in the hooks): the
`gortex` command of the devcontainer is a shim running `docker exec -i -w <folder> gortex gortex …` (stdin and
the terminal are forwarded). So the MCP server and the hooks work unchanged for the CLI and for the extension, and the
other `gortex` commands (`gortex status`, `gortex query`…) work in the terminal. The files written in the project are
yours: commit them, or add them to `.gitignore`.

To group projects (cross-repository queries), declare them in the global config, with the paths **seen by the daemon**
(`/workspaces/<folder>`, the same as in each devcontainer), e.g. `gortex workspace set <repo> <slug> --global`. A project
that is not mounted yet is served from the day its devcontainer starts for the first time.

The daemon container is **not removed** with the devcontainers (it is on the host, shared, and its index is worth
keeping). Remove it by hand: `docker rm -f gortex`, then `docker volume rm gortex-data`. To change the version, change
the option, remove the container and start a devcontainer.

## Limits

- Two projects with the same path in their devcontainer (`/workspaces/app` twice, from two places on the host) can't
  both be served: the second one gets a warning and is left alone.
- The daemon runs with the uid/gid of the devcontainer user that created it (the same for all your devcontainers, since
  Dev Containers aligns `vscode` with the host user): a devcontainer with another uid can't write in what the others made.
- With no devcontainer running, the daemon keeps running (small: about 12 MiB idle) and waits; Docker restarts it with
  the host. If a project folder is deleted from the host, Docker may recreate it empty on a restart, and the daemon
  keeps a stale entry until `gortex untrack`.
- The daemon sees the folder of **each** project mounted in it (read-write), not only the one of the current devcontainer.
- Two devcontainers starting for the first time at the same moment may race: start the second one again.
- Gortex watches the files of the workspace through the bind mount: on Docker Desktop (Windows/macOS), file events may
  be late.
- The hook (`deny` by default, the Gortex default) redirects the `Grep`, `Glob` and `Read` of Claude Code on indexed
  source to Gortex; it does not stop a `cat` or a `head` run through `Bash`. `hookMode: enrich` is a milder posture, but
  it only applies to `gortex init` (`plugin: false`): the hooks of the plugin have the default posture.
- The plugin is installed at user level, in the Claude Code config shared by your devcontainers, and its hooks run
  `gortex`: in a devcontainer without this feature they do nothing (the plugin stops silently when `gortex` is missing).
  The version of the plugin follows its marketplace, not the `version` option.
- The instruction profile is **global to the daemon**, so shared by all your devcontainers (and `gortex instructions
  switch` also writes the skills of Gortex in the home of the daemon container, which Claude Code does not read): a
  devcontainer that asks for another `instructionsProfile` switches it back at its start. Give the same value
  everywhere, or leave it empty where it must not change. The `@`-include of the profile text in
  `~/.claude/CLAUDE.md` (`gortex install`) is not wired, since it would be written in the daemon container: that is what
  the rules file is for.
- A rule, even a mandatory one, is followed by Claude Code, not enforced: the hooks only block the calls that name an
  indexed symbol, and a shell command (`ls`, `sed -n`…) is not stopped.
- The version `latest` is resolved when the image is built: it is not refreshed afterwards (pin a version to control it).
- GitHub Codespaces has no access to a host Docker: the feature does nothing useful there.

## Supported distributions

The ones of `docker-outside-of-docker` and `claude`: Debian, Ubuntu, Alpine, Fedora/Rocky (Dev Containers base images
recommended). The daemon container is Alpine, on `amd64` or `arm64`.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.2.0 | Switch the Gortex instruction profile to `full` and write `.claude/rules/gortex.md` by default (new options `instructionsProfile` and `rules`) |
| 1.1.0 | Wire Claude Code with the Gortex plugin by default (new option `plugin`) |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/claude-gortex/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
