#!/bin/sh
#
# Installs the scripts that replace, in an Alpine container, the glibc VSCodium server downloaded by the
# dev-containers-oss extension with its musl build. The server is only downloaded when the editor attaches, long after
# this build: the fix is done at runtime by fix-server.sh, started by the postStartCommand (see start.sh).
# On any other distribution the scripts are installed too (the postStartCommand has to find its file) but do nothing.
# A POSIX sh script: on a bare Alpine image there is no bash yet when this feature runs (it installs it below).

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

SHARE_DIR=/usr/local/share/alpine-fix-dev-containers-oss-extension

echo "Activating feature 'alpine-fix-dev-containers-oss-extension'"

if [ -f /etc/alpine-release ]; then
    # curl and tar download the musl server; the musl Node.js of the server needs libstdc++ and libgcc
    apk add --no-cache bash curl ca-certificates tar libstdc++ libgcc
else
    echo "Not an Alpine container: nothing to fix, the feature will do nothing."
fi

mkdir -p "${SHARE_DIR}"
for script in start.sh fix-server.sh; do
    cp "$(dirname "$0")/${script}" "${SHARE_DIR}/${script}"
    chmod 755 "${SHARE_DIR}/${script}"
done

echo "Done!"
