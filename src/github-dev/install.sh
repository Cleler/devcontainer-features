#!/usr/bin/env bash
#
# Prepares what the mount of hosts.yml needs (see "mounts" in devcontainer-feature.json).
# gh itself comes from the github-cli feature (dependsOn), which also supports Alpine.

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

echo "Activating feature 'github-dev'"

if ! gh --version >/dev/null 2>&1; then
    echo "gh not found: the github-cli feature should have installed it"
    exit 1
fi

# Docker would create ~/.config/gh owned by root when it bind-mounts hosts.yml: create it for vscode first
if id -u vscode >/dev/null 2>&1; then
    for dir in /home/vscode/.config /home/vscode/.config/gh; do
        if [ ! -d "${dir}" ]; then
            mkdir "${dir}"
            chown vscode:"$(id -gn vscode)" "${dir}"
        fi
    done
fi

echo "Done!"
