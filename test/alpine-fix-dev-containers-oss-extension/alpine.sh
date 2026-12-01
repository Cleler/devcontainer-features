#!/bin/bash

# On Alpine, a glibc VSCodium server (the one the dev-containers-oss extension installs) is replaced with its musl build.
# The release is downloaded from GitHub, as the feature does.

set -e

source dev-container-features-test-lib

SHARE_DIR=/usr/local/share/alpine-fix-dev-containers-oss-extension
VERSION=1.126.04524
SERVER_DIR="${HOME}/.vscodium-server/bin/test-commit"

interpreter() {
    head -c 2048 "$1" | grep -ao '/lib[^ ]*ld-[a-z0-9._-]*' | head -n 1
}

# The watcher started by the postStartCommand would fix the server at the same time as the --once run below
kill "$(cat ~/.alpine-fix-dev-containers-oss-extension.pid)"

mkdir -p "${SERVER_DIR}"
curl -fsSL "https://github.com/VSCodium/vscodium/releases/download/${VERSION}/vscodium-reh-linux-x64-${VERSION}.tar.gz" \
    | tar -xz -C "${SERVER_DIR}" --strip-components=1

check "the server is a glibc one" bash -c "$(declare -f interpreter); interpreter '${SERVER_DIR}/node' | grep -q ld-linux"
check "the fix succeeds" "${SHARE_DIR}/fix-server.sh" --once
check "the server is now a musl one" bash -c "$(declare -f interpreter); interpreter '${SERVER_DIR}/node' | grep -q ld-musl"
check "the musl node runs" "${SERVER_DIR}/node" --version
check "no temporary directory is left" bash -c "test -z \"\$(ls -A ${HOME}/.vscodium-server/bin | grep -v '^test-commit\$')\""
check "a second run changes nothing" "${SHARE_DIR}/fix-server.sh" --once

# The watcher started by start.sh fixes a server that appears later
rm -rf "${SERVER_DIR}"
"${SHARE_DIR}/start.sh"
mkdir -p "${HOME}/.vscodium-server/bin/watched-commit"
curl -fsSL "https://github.com/VSCodium/vscodium/releases/download/${VERSION}/vscodium-reh-linux-x64-${VERSION}.tar.gz" \
    | tar -xz -C "${HOME}/.vscodium-server/bin/watched-commit" --strip-components=1
check "the watcher fixes a server that appears" bash -c "$(declare -f interpreter); for i in \$(seq 1 60); do interpreter '${HOME}/.vscodium-server/bin/watched-commit/node' | grep -q ld-musl && exit 0; sleep 1; done; exit 1"

reportResults
