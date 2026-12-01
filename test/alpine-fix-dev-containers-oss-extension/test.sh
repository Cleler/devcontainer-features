#!/bin/bash

# This test file will be executed against an auto-generated devcontainer.json that
# includes the 'alpine-fix-dev-containers-oss-extension' Feature with no options, on every image of the CI matrix.
# On an Alpine image it also checks what is installed; the replacement of the server is in the alpine scenario.
#
# This test can be run with the following command:
#
#    devcontainer features test    \
#               --features alpine-fix-dev-containers-oss-extension \
#               --remote-user root \
#               --skip-scenarios   \
#               --base-image mcr.microsoft.com/devcontainers/base:ubuntu \
#               /path/to/this/repo

set -e

source dev-container-features-test-lib

SHARE_DIR=/usr/local/share/alpine-fix-dev-containers-oss-extension

# The postStartCommand has to find its file, on every distribution
check "start.sh is installed" test -x "${SHARE_DIR}/start.sh"
check "fix-server.sh is installed" test -x "${SHARE_DIR}/fix-server.sh"
check "start.sh succeeds" "${SHARE_DIR}/start.sh"
check "fix-server.sh --once succeeds with no server" "${SHARE_DIR}/fix-server.sh" --once

if [ -f /etc/alpine-release ]; then
    check "the watcher is started on Alpine" bash -c "sleep 1; kill -0 \"\$(cat ~/.alpine-fix-dev-containers-oss-extension.pid)\""
else
    check "nothing is started outside Alpine" bash -c "! test -e ~/.alpine-fix-dev-containers-oss-extension.pid"
fi

reportResults
