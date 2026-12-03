#!/usr/bin/env bash
#
# gh itself, and its authentication (the mounted token), come from the github-cli feature (dependsOn): this script only checks that gh is there.
# The extensions of the editor are installed by the editor (see "customizations" in devcontainer-feature.json).

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

echo "Activating feature 'github-dev'"

if ! gh --version > /dev/null 2>&1; then
    echo "gh not found: the github-cli feature should have installed it"
    exit 1
fi

echo "Done!"
