#!/bin/bash
# Prints the subjects of the commits that touch src/<id>/ (README.md and NOTES.md excluded) since the previous tag
# of the feature, one per line. The merge commits ("Merge pull request #n ...") and the commits of the
# 'Automated maintenance' workflow are left out: they say nothing about the feature.
#
# The subject is the first paragraph of the commit message (see 'Commit messages' in AGENTS.md).
#
# usage: changes.sh <id> [previous-tag] [--hash]   (no previous tag: every commit of the feature;
#        --hash: "<full hash> <subject>" instead of "<subject>")
set -euo pipefail

id="$1"
previous_tag="${2:-}"
format="%s"
[ "${3:-}" != "--hash" ] || format="%H %s"
src="src/${id}"
range="HEAD"
[ -z "${previous_tag}" ] || range="${previous_tag}..HEAD"

git log --no-merges --invert-grep --grep='^Automated maintenance' --format="${format}" "${range}" -- "${src}" ":!${src}/README.md" ":!${src}/NOTES.md"
