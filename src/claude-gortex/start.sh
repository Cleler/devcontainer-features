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

# One daemon for all the devcontainers (and so one global config, ~/.gortex in the volume, with all the projects).
# The mounts of a container are fixed at its creation: the ones it has are kept in a label, and a project it does not
# know yet makes the container be recreated with all of them (the index and the config are in the volume).
container=gortex
volume=gortex-data
image=claude-gortex:$VERSION
entry=$type'|'$host_source'|'$dest

if ! docker image inspect "$image" >/dev/null 2>&1; then
    log "building $image (Gortex $VERSION)"
    docker build -q -t "$image" --build-arg "GORTEX_VERSION=$VERSION" - <"$SHARE/Dockerfile" >/dev/null
fi

known="" state=missing
if out=$(docker container inspect -f '{{.State.Running}}|{{index .Config.Labels "claude-gortex.mounts"}}' "$container" 2>/dev/null); then
    state=${out%%|*}
    known=${out#*|}
fi

case ";$known;" in
    *";$entry;"*) ;;
    *)
        # a destination already taken by another source can't be served: both would be /workspaces/<same name>
        case ";$known;" in
            *"|$dest;"*) log "WARNING: $dest is already mounted in the daemon from another place: this project is not served"; exit 1 ;;
        esac
        known=${known:+$known;}$entry
        if [ "$state" != missing ]; then
            log "a new project ($dest): recreating $container with its mount"
            docker stop -t 30 "$container" >/dev/null
            docker rm "$container" >/dev/null
            state=missing
        fi
        ;;
esac

case "$state" in
    true) ;;
    false)
        log "starting $container"
        if ! docker start "$container" >/dev/null 2>&1; then
            # typically a project folder that is gone from the host: start again with this project only
            log "could not start $container (a mounted folder is gone?): recreating it with this project only"
            docker rm -f "$container" >/dev/null
            known=$entry
            state=missing
        fi
        ;;
esac

case "$state" in
    true|false) ;;
    *)
        log "creating $container"
        mount_args=()
        IFS=';' read -ra entries <<<"$known"
        for e in "${entries[@]}"; do
            IFS='|' read -r _type _source _dest <<<"$e"
            mount_args+=(-v "$_source:$_dest")
        done
        docker run -d --name "$container" --restart unless-stopped \
            --label claude-gortex=1 --label "claude-gortex.mounts=$known" \
            --user "$(id -u):$(id -g)" \
            -v "$volume:/gortex-home/.gortex" \
            "${mount_args[@]}" \
            "$image" sh -c 'rm -f "$HOME"/.gortex/cache/daemon.pid "$HOME"/.gortex/cache/daemon.sock; exec gortex daemon start' >/dev/null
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

# The instruction profile of Gortex (the guidance and the tools served to the agents) is global to the daemon: it is
# switched only when it is not the active one (marked '*' in the list). It applies to the new sessions.
if [ -n "$INSTRUCTIONS_PROFILE" ]; then
    # (the list is written on stderr)
    profiles=$(gx instructions list 2>&1 || true)
    if ! grep -q "^\* *$INSTRUCTIONS_PROFILE " <<<"$profiles"; then
        log "switching the instruction profile of Gortex to $INSTRUCTIONS_PROFILE"
        gx instructions switch "$INSTRUCTIONS_PROFILE" >&2 || log "the switch of the instruction profile failed"
    fi
fi

# The rule that tells Claude Code to go through Gortex whenever it can: written once, a file that exists is never touched.
rules_file=$workdir/.claude/rules/gortex.md
if [ "$RULES" = true ] && [ ! -e "$rules_file" ]; then
    { mkdir -p "$(dirname "$rules_file")" && install -m 644 "$SHARE/rules.md" "$rules_file"; } \
        && log "wrote $rules_file" || log "could not write $rules_file"
fi

# Claude Code is wired by the Gortex plugin (MCP server, hooks, skills and sub-agents, in the Claude Code config shared by
# all the devcontainers): its marketplace and the plugin are added once, both commands are idempotent. The plugin runs
# 'gortex', which is the shim of this devcontainer.
init_agents=$(printf '%s' "$AGENTS" | tr -d ' ')
init_args=()
if [ "$PLUGIN" = true ]; then
    if command -v claude >/dev/null; then
        if ! claude plugin list 2>/dev/null | grep -q 'gortex@gortex'; then
            log "installing the Gortex plugin of Claude Code"
            { claude plugin marketplace add gortexhq/claude-plugin && claude plugin install gortex@gortex; } >&2 \
                || log "the installation of the Gortex plugin failed"
        fi
    else
        log "claude not found: the Gortex plugin is not installed"
    fi
    # 'gortex init' must not wire Claude Code too: everything would be registered twice
    init_agents=$(printf '%s' "$init_agents" | tr ',' '\n' | grep -vx 'claude-code' | paste -sd, - || true)
    init_args=(--agents-skip claude-code)
fi

if [ "$AUTO_INIT" = true ] && [ -n "$init_agents" ] && ! grep -qs '"gortex"' "$workdir/.mcp.json"; then
    log "gortex init in $workdir"
    gx init --yes --agents="$init_agents" "${init_args[@]}" --hook-mode="$HOOK_MODE" >&2 || log "gortex init failed"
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
