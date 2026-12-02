#!/usr/bin/env bash

# This file is part of helpers4.
# Copyright (C) 2025 baxyz
# SPDX-License-Identifier: LGPL-3.0-or-later
#
# Installs github-dev devcontainer feature.
# - GitHub CLI (gh) from the github-cli feature

set -e

echo "Setting up github-dev devcontainer feature..."
echo ""

# ============================================================================
# 2. gh comes from our github-cli feature (dependsOn), which also supports Alpine
# (this differs from the official feature, which downloaded gh itself)
# ============================================================================

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# Verify
if gh --version >/dev/null 2>&1; then
    echo "gh ready: $(gh --version | head -1)"
else
    echo "gh verification failed: the github-cli feature should have installed it"
    exit 1
fi

# ============================================================================
# 2b. Directory of the hosts.yml mount (see "mounts" in devcontainer-feature.json)
# (this differs from the official feature) Docker would create ~/.config/gh owned by root
# ============================================================================

if id -u vscode >/dev/null 2>&1; then
    for dir in /home/vscode/.config /home/vscode/.config/gh; do
        if [ ! -d "${dir}" ]; then
            mkdir "${dir}"
            chown vscode:"$(id -gn vscode)" "${dir}"
        fi
    done
fi

# ============================================================================
# 3. Install gh auto-auth profile.d script
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
install -m 0644 "${SCRIPT_DIR}/gh-auth.sh" /etc/profile.d/gh-auth.sh
echo "gh-auth.sh installed to /etc/profile.d/gh-auth.sh"

# ============================================================================
# Summary
# ============================================================================

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "github-dev feature installed!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Installed:"
echo "   $(gh --version | head -1)"
echo ""
echo "Auto-auth: set GH_TOKEN or GITHUB_TOKEN env var to authenticate gh on shell startup"
echo ""
echo "VS Code extensions (installed by devcontainer spec):"
echo "   github.vscode-pull-request-github"
echo "   github.vscode-github-actions"
