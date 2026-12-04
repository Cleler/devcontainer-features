#!/bin/bash
# Starts (or reuses) the Gortex daemon container of this project on the host's Docker, tracks the workspace in it,
# and wires the project to Claude Code. Run at each start of the devcontainer (postStartCommand), from the
# workspace folder; also by the 'gortex' shim when the daemon is not known yet. Idempotent.
set -euo pipefail

SHARE=/usr/local/share/claude-gortex
STATE=/tmp/claude-gortex
# shellcheck source=/dev/null
. "$SHARE/options.env"

log() { echo "[claude-gortex] $*" >&2; }

command -v docker >/dev/null || { log "docker CLI not found"; exit 1; }
docker version >/dev/null 2>&1 || { log "cannot reach the Docker daemon of the host (is its socket mounted?)"; exit 1; }

workdir=$(pwd -P)

# The workspace as seen by the host: the mount of this very container that holds the current folder.
# (The container id is its hostname.) The longest destination wins.
best=""
best_dest=""
while IFS='|' read -r type name source dest; do
    [ -n "$dest" ] && [ "$dest" != / ] || continue
    case "$workdir/" in "$dest"/*) ;; *) continue ;; esac
    if [ "${#dest}" -gt "${#best_dest}" ]; then
        best=$type'|'$name'|'$source'|'$dest
        best_dest=$dest
    fi
done < <(docker inspect -f '{{range .Mounts}}{{.Type}}{{"|"}}{{.Name}}{{"|"}}{{.Source}}{{"|"}}{{.Destination}}{{"\n"}}{{end}}' "$(hostname)" 2>/dev/null)

if [ -z "$best" ]; then
    log "the folder $workdir is not a mount of this container: nothing to do (the workspace must be a bind mount or a volume)"
    exit 1
fi
IFS='|' read -r type name source dest <<<"$best"
if [ "$type" = volume ]; then
    host_source=$name
else
    host_source=$source
fi

key=$(printf '%s:%s' "$type" "$host_source" | sha1sum | cut -c1-12)
container=gortex-$key
image=claude-gortex:$VERSION

if ! docker image inspect "$image" >/dev/null 2>&1; then
    log "building $image (Gortex $VERSION)"
    docker build -q -t "$image" --build-arg "GORTEX_VERSION=$VERSION" - <"$SHARE/Dockerfile" >/dev/null
fi

state=$(docker inspect -f '{{.State.Running}}' "$container" 2>/dev/null || echo missing)
case "$state" in
    true) ;;
    false) log "starting $container"; docker start "$container" >/dev/null ;;
    *)
        log "creating $container"
        docker run -d --name "$container" --restart unless-stopped \
            --label claude-gortex=1 \
            --user "$(id -u):$(id -g)" \
            -v "$container-data:/gortex-home/.gortex" \
            -v "$host_source:$dest" \
            "$image" gortex daemon start >/dev/null
        ;;
esac

install -d -m 1777 "$STATE" 2>/dev/null || true
printf '%s\n' "$container" >"$STATE/container"
printf '%s\n' "$dest" >"$STATE/workspace"

for _ in $(seq 1 60); do
    docker exec "$container" gortex daemon status >/dev/null 2>&1 && break
    sleep 1
done

gx() { docker exec -w "$workdir" "$container" gortex "$@"; }

gx track "$workdir" >&2 || log "gortex track failed"

if [ "$AUTO_INIT" = true ] && ! grep -qs '"gortex"' "$workdir/.mcp.json"; then
    log "gortex init in $workdir"
    gx init --yes --agents="$AGENTS" --hook-mode="$HOOK_MODE" >&2 || log "gortex init failed"
fi

# Claude Code asks to approve the servers of a project's .mcp.json: approve gortex ourselves.
settings=$workdir/.claude/settings.local.json
if [ -f "$workdir/.mcp.json" ] && grep -q '"gortex"' "$workdir/.mcp.json" && command -v jq >/dev/null; then
    mkdir -p "$workdir/.claude"
    [ -f "$settings" ] || echo '{}' >"$settings"
    tmp=$(mktemp)
    if jq '.enabledMcpjsonServers = ((.enabledMcpjsonServers // []) + ["gortex"] | unique)' "$settings" >"$tmp"; then
        cat "$tmp" >"$settings"
    fi
    rm -f "$tmp"
fi
log "ready: $container"
