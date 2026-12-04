#!/bin/bash
# 'gortex' of the devcontainer: runs the real one in the daemon container of the project (see start.sh).
# Both the MCP server of .mcp.json ('gortex mcp') and the hooks of .claude/settings.local.json
# ('/usr/local/bin/gortex hook') go through it, for Claude Code CLI and VS Code extension alike.
STATE=/tmp/claude-gortex

if [ ! -s "$STATE/container" ]; then
    /usr/local/share/claude-gortex/start.sh >&2 || exit 1
fi
container=$(cat "$STATE/container")
workspace=$(cat "$STATE/workspace" 2>/dev/null)

# The workspace is mounted at the same path in the daemon container; elsewhere, run from /.
workdir=/
case "$PWD/" in "$workspace"/*) workdir=$PWD ;; esac

flags=(-i)
[ -t 0 ] && [ -t 1 ] && flags=(-it)
exec docker exec "${flags[@]}" -w "$workdir" "$container" gortex "$@"
