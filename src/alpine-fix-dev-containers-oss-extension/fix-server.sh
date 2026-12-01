#!/bin/sh
#
# Replaces the glibc VSCodium server that the dev-containers-oss extension installs in ~/.vscodium-server/bin/<commit>
# (it always asks for the "linux" build, never the "alpine" one) with the musl build of the same version.
#
#   fix-server.sh          watches ~/.vscodium-server*/bin/ until the container stops (what start.sh runs)
#   fix-server.sh --once   fixes the servers present now and exits (non-zero if one could not be fixed)

SERVER_DIRS="${HOME}/.vscodium-server*/bin"
PID_FILE="${HOME}/.alpine-fix-dev-containers-oss-extension.pid"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') alpine-fix-dev-containers-oss-extension: $*"
}

server_arch() {
    case "$(uname -m)" in
        x86_64) echo x64 ;;
        aarch64 | arm64) echo arm64 ;;
        armv7l) echo armhf ;;
        *) uname -m ;;
    esac
}

# The interpreter of an ELF file is in its first bytes: /lib64/ld-linux-* for glibc, /lib/ld-musl-* for musl
is_glibc_server() {
    [ -f "$1/node" ] && head -c 2048 "$1/node" | grep -aq 'ld-linux'
}

is_stub() {
    [ -f "$1/node" ] && head -c 512 "$1/node" | grep -aq 'alpine-fix-stub'
}

# The extension runs the server the moment it is unpacked, long before the musl build is downloaded. Until then, a stub
# stands for node: it waits for the musl server to replace it, then runs it. It is moved over node (the extension keeps
# writing the glibc node in the file it opened, which is no longer reachable), so it can be put while the server is unpacked.
put_stub() {
    stub="$1/.alpine-fix-stub"
    cat > "${stub}" << 'EOF_STUB'
#!/bin/sh
# alpine-fix-stub: waits for fix-server.sh to replace this file with the musl node, then runs it
i=0
while head -c 512 "$0" | grep -aq 'alpine-fix-stub'; do
    i=$((i + 1))
    [ "$i" -le 1200 ] || { echo "alpine-fix-dev-containers-oss-extension: the musl server was not installed" >&2; exit 1; }
    sleep 0.5
done
exec "$0" "$@"
EOF_STUB
    chmod 755 "${stub}" && mv -f "${stub}" "$1/node"
    log "stub put in place of the glibc node of $1"
}

dir_size() {
    du -sk "$1" 2> /dev/null | cut -f1
}

fix_server() {
    dir="$1"
    bin_dir="$(dirname "${dir}")"
    name="$(basename "${dir}")"
    new="${bin_dir}/.alpine-fix-${name}-new"
    old="${bin_dir}/.alpine-fix-${name}-old"

    # The product.json of the server says where it comes from: the same URL, for the alpine build
    template="$(sed -n 's/.*"serverDownloadUrlTemplate": *"\([^"]*\)".*/\1/p' "${dir}/product.json" | head -n 1)"
    url="$(printf '%s' "${template}" | sed -e 's/\${os}/alpine/g' -e "s/\\\${arch}/$(server_arch)/g")"
    case "${url}" in
        https://*'${'* | '')
            log "cannot find the URL of the musl server in ${dir}/product.json"
            return 1
            ;;
    esac

    log "replacing the glibc server ${dir} with ${url}"
    rm -rf "${new}" "${old}"
    mkdir -p "${new}"
    if ! curl -fsSL "${url}" | tar -xz -C "${new}" --strip-components=1; then
        log "download of ${url} failed"
        rm -rf "${new}"
        return 1
    fi
    if [ ! -f "${new}/node" ] || is_glibc_server "${new}" || is_stub "${new}"; then
        log "${url} is not a musl server"
        rm -rf "${new}"
        return 1
    fi

    mv "${dir}" "${old}" && mv "${new}" "${dir}" && rm -rf "${old}"
    log "done: ${dir} is a musl server"
}

# $1 = "once" to not wait for the end of the download of the extension
scan() {
    status=0
    for dir in ${SERVER_DIRS}/*/; do
        dir="${dir%/}"
        if is_glibc_server "${dir}"; then
            [ "$1" = once ] || put_stub "${dir}"
        elif ! is_stub "${dir}"; then
            continue
        fi
        if [ "$1" != once ]; then
            # The extension is still unpacking the server while its size changes
            size="$(dir_size "${dir}")"
            sleep 1
            [ "${size}" = "$(dir_size "${dir}")" ] || continue
            [ -f "${dir}/product.json" ] && [ -x "${dir}/bin/codium-server" ] || continue
        fi
        fix_server "${dir}" || {
            status=1
            [ "$1" = once ] || sleep 30
        }
    done
    return "${status}"
}

[ -f /etc/alpine-release ] || exit 0

if [ "$1" = "--once" ]; then
    scan once
    exit $?
fi

echo $$ > "${PID_FILE}"
log "watching ${SERVER_DIRS}"
while :; do
    scan
    sleep 0.2
done
