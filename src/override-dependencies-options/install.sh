#!/bin/bash
#
# Keeps the rules the user wrote as options of this feature, and installs the hook that applies them: the hook is read by every
# bash script that starts after this feature (BASH_ENV, see "containerEnv" in devcontainer-feature.json), so it has to be the
# first feature installed (overrideFeatureInstallOrder).

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

SHARE_DIR=/usr/local/share/override-dependencies-options

echo "Activating feature 'override-dependencies-options'"

mkdir -p "${SHARE_DIR}"
cp "$(dirname "${BASH_SOURCE[0]}")/hook.sh" "${SHARE_DIR}/hook.sh"
chmod 644 "${SHARE_DIR}/hook.sh"

# The options of this feature are the rules: the CLI writes every option it is given, declared or not, in this file, one
# NAME="value" line each, with the name made of the reference, the version and the option (see the NOTES).
: > "${SHARE_DIR}/rules"
if [ -f ./devcontainer-features.env ]; then
    while IFS= read -r line || [ -n "${line}" ]; do
        [ -n "${line}" ] || continue
        # NAME="value" -> NAME=value
        rule="$(printf '%s' "${line}" | sed 's/^\([A-Za-z0-9_]*\)="\(.*\)"$/\1=\2/')"
        printf '%s\n' "${rule}" >> "${SHARE_DIR}/rules"
        echo "[override-dependencies-options] rule: ${rule}"
    done < ./devcontainer-features.env
fi
if [ ! -s "${SHARE_DIR}/rules" ]; then
    echo "[override-dependencies-options] no rule: nothing will be overridden"
fi
chmod 644 "${SHARE_DIR}/rules"

echo "Done!"
