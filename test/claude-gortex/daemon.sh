#!/bin/bash

# The daemon runs in a container of the host's Docker, the workspace is tracked and wired to Claude Code.

set -e

source dev-container-features-test-lib

# The postStartCommand runs from the workspace folder: do the same by hand, once the folder is a git repository
# (the lifecycle may already have run it before the repository existed: the script is idempotent).
workspace=$(ls -d /workspaces/*/ | head -1)
workspace=${workspace%/}
cd "$workspace"
git init -q . 2>/dev/null || true
/usr/local/share/claude-gortex/start.sh

check "options file carries the hook mode" grep -q "HOOK_MODE='enrich'" /usr/local/share/claude-gortex/options.env
check "daemon container is running" bash -c "[ \"\$(docker inspect -f '{{.State.Running}}' \"\$(cat /tmp/claude-gortex/container)\")\" = true ]"
check "daemon container is labelled" bash -c "docker ps -q --filter label=claude-gortex=1 | grep -q ."
check "the shim reaches the real gortex" bash -c "gortex version | grep -q '^gortex v'"
check "the workspace is tracked" bash -c "gortex status | grep -q \"$(basename "$workspace")\""
check ".mcp.json declares gortex" grep -q '"gortex"' .mcp.json
check "hooks go through the shim" grep -q '/usr/local/bin/gortex hook' .claude/settings.local.json
check "the MCP server is approved" bash -c "jq -e '.enabledMcpjsonServers | index(\"gortex\")' .claude/settings.local.json"
check "the hook reads its stdin through the shim" bash -c "echo '{}' | gortex hook"
check "start.sh is idempotent" bash -c "n=\$(docker ps -aq --filter label=claude-gortex=1 | wc -l); /usr/local/share/claude-gortex/start.sh && [ \"\$(docker ps -aq --filter label=claude-gortex=1 | wc -l)\" = \"\$n\" ]"

reportResults
