#!/bin/bash
#
# Installs the script that, once the container is created, points the shells at the history volume, and Atuin.
# The volume itself is only there at runtime (see "mounts" in devcontainer-feature.json), so everything that
# touches it is done by setup-volume.sh and setup-atuin.sh, run as the remote user by the postCreateCommand.

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo 'Script must be run as root. Use sudo, su, or add "USER root" to your Dockerfile before running this script.'
    exit 1
fi

SHARE_DIR=/usr/local/share/shell-history
MAX_HISTORY_SIZE="${MAXHISTORYSIZE:-unlimited}"
INSTALL_ATUIN="${INSTALLATUIN:-true}"
ATUIN_VERSION="${ATUINVERSION:-latest}"

case "${MAX_HISTORY_SIZE}" in
    unlimited) ;;
    ''|*[!0-9]*)
        echo "Invalid maxHistorySize '${MAX_HISTORY_SIZE}': a number or 'unlimited' is expected."
        exit 1
        ;;
esac

echo "Activating feature 'shell-history'"

# Installs the packages given as arguments with the package manager of the distribution
install_packages() {
    if command -v apt-get > /dev/null 2>&1; then
        apt-get update -y
        apt-get install -y --no-install-recommends "$@"
    elif command -v apk > /dev/null 2>&1; then
        apk add --no-cache "$@"
    elif command -v dnf > /dev/null 2>&1; then
        dnf install -y "$@"
    elif command -v microdnf > /dev/null 2>&1; then
        microdnf install -y "$@"
    elif command -v yum > /dev/null 2>&1; then
        yum install -y "$@"
    else
        echo "No supported package manager (apt, apk, dnf, microdnf, yum) to install: $*"
        return 1
    fi
}

# Installs Atuin from the release of its repository: the static (musl) build runs on glibc and on musl (Alpine) alike.
# The distributions don't package a recent Atuin (the one of Alpine is old, and Debian has none), and a configuration
# written for a recent Atuin is refused by an old one.
install_atuin() {
    local arch version_path tmp
    case "$(uname -m)" in
        x86_64 | amd64) arch=x86_64 ;;
        aarch64 | arm64) arch=aarch64 ;;
        *)
            echo "Atuin is not built for $(uname -m): set installAtuin to false."
            return 1
            ;;
    esac

    if ! command -v curl > /dev/null 2>&1 || ! command -v tar > /dev/null 2>&1; then
        install_packages curl tar ca-certificates
    fi

    if [ "${ATUIN_VERSION}" = latest ]; then
        version_path="latest/download"
    else
        version_path="download/v${ATUIN_VERSION#v}"
    fi

    tmp="$(mktemp -d)"
    echo "Downloading Atuin (${ATUIN_VERSION}, ${arch})..."
    curl -fsSL "https://github.com/atuinsh/atuin/releases/${version_path}/atuin-${arch}-unknown-linux-musl.tar.gz" | tar -xz -C "${tmp}"
    install -m 0755 "${tmp}/atuin-${arch}-unknown-linux-musl/atuin" /usr/local/bin/atuin
    rm -rf "${tmp}"
    echo "Installed: $(atuin --version)"
}

mkdir -p "${SHARE_DIR}"
for script in setup-volume.sh setup-atuin.sh; do
    cp "$(dirname "${BASH_SOURCE[0]}")/${script}" "${SHARE_DIR}/${script}"
    chmod 755 "${SHARE_DIR}/${script}"
done
echo "${MAX_HISTORY_SIZE}" > "${SHARE_DIR}/max-history-size"

if [ "${INSTALL_ATUIN}" = true ]; then
    install_atuin
fi
# What setup-volume.sh reads to know whether to set Atuin up
echo "${INSTALL_ATUIN}" > "${SHARE_DIR}/install-atuin"

echo "Done!"
