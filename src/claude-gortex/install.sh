#!/bin/bash
set -e

echo "Activating feature 'claude-gortex'"

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

# The option ids are exposed as upper-case environment variables.
VERSION=${VERSION:-latest}
AUTOINIT=${AUTOINIT:-true}
AGENTS=${AGENTS:-claude-code}
HOOKMODE=${HOOKMODE:-deny}
PLUGIN=${PLUGIN:-true}
INSTRUCTIONSPROFILE=${INSTRUCTIONSPROFILE:-full}
RULES=${RULES:-true}

# The name of a profile is used in a pattern: letters, digits, '-' and '_' only (empty: leave the profile as it is)
case "$INSTRUCTIONSPROFILE" in
    *[!A-Za-z0-9_-]*)
        echo "Invalid instructionsProfile '$INSTRUCTIONSPROFILE': a profile name (full, core, localization) or nothing is expected." >&2
        exit 1
        ;;
esac

# jq (merges the approval of the MCP server into the project's settings) and curl-free: Gortex itself
# is downloaded and run in the daemon container, nothing of it is installed here.
if ! command -v jq >/dev/null 2>&1; then
    if command -v apt-get >/dev/null 2>&1; then
        apt-get update -y && apt-get install -y --no-install-recommends jq && rm -rf /var/lib/apt/lists/*
    elif command -v dnf >/dev/null 2>&1; then
        dnf install -y jq && dnf clean all
    elif command -v microdnf >/dev/null 2>&1; then
        microdnf install -y jq && microdnf clean all
    elif command -v yum >/dev/null 2>&1; then
        yum install -y jq && yum clean all
    elif command -v apk >/dev/null 2>&1; then
        apk add --no-cache jq
    else
        echo "No supported package manager found to install jq" >&2
        exit 1
    fi
fi

FEATURE_DIR="$(cd "$(dirname "$0")" && pwd)"
SHARE=/usr/local/share/claude-gortex
install -d -m 755 "$SHARE"
install -m 644 "$FEATURE_DIR/Dockerfile" "$SHARE/Dockerfile"
install -m 755 "$FEATURE_DIR/start.sh" "$SHARE/start.sh"
install -m 755 "$FEATURE_DIR/gortex-shim.sh" /usr/local/bin/gortex
install -m 644 "$FEATURE_DIR/rules.md" "$SHARE/rules.md"

cat >"$SHARE/options.env" <<OPTS
VERSION='$VERSION'
AUTO_INIT='$AUTOINIT'
AGENTS='$AGENTS'
HOOK_MODE='$HOOKMODE'
PLUGIN='$PLUGIN'
INSTRUCTIONS_PROFILE='$INSTRUCTIONSPROFILE'
RULES='$RULES'
OPTS
chmod 644 "$SHARE/options.env"
