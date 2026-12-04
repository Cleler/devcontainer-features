#!/bin/bash

# Default options: Claude Code is wired by the Gortex plugin, 'gortex init' does not write anything in the project.

set -e

source dev-container-features-test-lib

workspace=$(ls -d /workspaces/*/ | head -1)
workspace=${workspace%/}
cd "$workspace"
git init -q . 2>/dev/null || true
/usr/local/share/claude-gortex/start.sh

check "options file enables the plugin" grep -q "PLUGIN='true'" /usr/local/share/claude-gortex/options.env
check "daemon container is running" bash -c "[ \"\$(docker inspect -f '{{.State.Running}}' \"\$(cat /tmp/claude-gortex/container)\")\" = true ]"
check "the workspace is tracked" bash -c "gortex status | grep -q \"$(basename "$workspace")\""
check "the plugin is installed" bash -c "claude plugin list | grep -q 'gortex@gortex'"
check "the plugin is enabled" bash -c "claude plugin list --json | jq -e '.[] | select(.id == \"gortex@gortex\") | .enabled'"
check "the plugin runs the shim" bash -c "claude plugin list --json | jq -e '.[] | select(.id == \"gortex@gortex\") | .mcpServers.gortex.command == \"gortex\"'"
check "no .mcp.json written" bash -c "[ ! -e .mcp.json ]"
check "no settings written" bash -c "[ ! -e .claude/settings.local.json ]"
check "start.sh is idempotent" bash -c "/usr/local/share/claude-gortex/start.sh && [ \"\$(claude plugin list --json | jq '[.[] | select(.id == \"gortex@gortex\")] | length')\" = 1 ]"
check "the instruction profile is full" bash -c "gortex instructions list 2>&1 | grep -q '^\* *full '"
check "the rules file is written" test -s .claude/rules/gortex.md
check "an existing rules file is kept" bash -c "echo mine > .claude/rules/gortex.md && /usr/local/share/claude-gortex/start.sh && [ \"\$(cat .claude/rules/gortex.md)\" = mine ]"

reportResults
