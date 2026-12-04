#!/bin/bash

# autoInit=false: the daemon runs and the workspace is tracked, but the project is left untouched.

set -e

source dev-container-features-test-lib

workspace=$(ls -d /workspaces/*/ | head -1)
workspace=${workspace%/}
cd "$workspace"
git init -q . 2>/dev/null || true
/usr/local/share/claude-gortex/start.sh

check "daemon container is running" bash -c "[ \"\$(docker inspect -f '{{.State.Running}}' \"\$(cat /tmp/claude-gortex/container)\")\" = true ]"
check "the workspace is tracked" bash -c "gortex status | grep -q \"$(basename "$workspace")\""
check "no .mcp.json written" bash -c "[ ! -e .mcp.json ]"
check "no settings written" bash -c "[ ! -e .claude/settings.local.json ]"
check "no rules written (rules=false)" bash -c "[ ! -e .claude/rules/gortex.md ]"

reportResults
