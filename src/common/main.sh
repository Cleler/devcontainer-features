#!/bin/bash
# Run by install.sh, which makes sure bash is there. The structure is the one of common-utils:
# install.sh, main.sh, and scripts/ for the files it installs.
set -e

FEATURE_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

INSTALL_OH_MY_BASH="${INSTALLOHMYBASH:-"true"}"
INSTALL_OH_MY_BASH_CONFIG="${INSTALLOHMYBASHCONFIG:-"true"}"
OH_MY_BASH_THEME="${OHMYBASHTHEME:-"devcontainers"}"

# The user created by common-utils (see "dependsOn" in devcontainer-feature.json)
USERNAME="vscode"

if [ "${INSTALL_OH_MY_BASH}" != "true" ]; then
    echo "(*) Oh My Bash! not requested, nothing to do."
    exit 0
fi

# Package manager detection: only to get git, when the git feature didn't leave it
install_git() {
    if type git > /dev/null 2>&1; then
        return
    fi
    if type apt-get > /dev/null 2>&1; then
        apt-get update -y && apt-get -y install --no-install-recommends git ca-certificates
        rm -rf /var/lib/apt/lists/*
    elif type dnf > /dev/null 2>&1; then
        dnf -y install git
    elif type microdnf > /dev/null 2>&1; then
        microdnf -y install git
    elif type yum > /dev/null 2>&1; then
        yum -y install git
    elif type apk > /dev/null 2>&1; then
        apk add --no-cache git ca-certificates
    else
        echo "(!) No supported package manager (apt, dnf, microdnf, yum, apk) to install git."
        exit 1
    fi
}

install_git

if ! id -u "${USERNAME}" > /dev/null 2>&1; then
    echo "(!) The user ${USERNAME} doesn't exist: it is created by the common-utils feature."
    exit 1
fi
group_name="$(id -gn "${USERNAME}")"
user_home="$(getent passwd "${USERNAME}" | cut -d: -f6)"

# Validate the theme name to prevent injection (alphanumeric, hyphens, underscores and dots)
if ! echo "${OH_MY_BASH_THEME}" | grep -qE '^[a-zA-Z0-9_.-]+$'; then
    echo "Warning: Invalid theme name '${OH_MY_BASH_THEME}'. Using default 'devcontainers' theme."
    OH_MY_BASH_THEME="devcontainers"
fi

# Adapted, simplified inline Oh My Bash! install steps, like common-utils does for Oh My Zsh!
# See https://github.com/ohmybash/oh-my-bash/blob/master/tools/install.sh for the official script.
user_rc_file="${user_home}/.bashrc"
oh_my_install_dir="${user_home}/.oh-my-bash"
template_path="${oh_my_install_dir}/templates/bashrc.osh-template"

if [ ! -d "${oh_my_install_dir}" ]; then
    umask g-w,o-w
    mkdir -p "${oh_my_install_dir}"
    git clone --depth=1 \
        -c core.eol=lf \
        -c core.autocrlf=false \
        -c fsck.zeroPaddedFilemode=ignore \
        -c fetch.fsck.zeroPaddedFilemode=ignore \
        -c receive.fsck.zeroPaddedFilemode=ignore \
        "https://github.com/ohmybash/oh-my-bash" "${oh_my_install_dir}" 2>&1

    # Shrink git while still enabling updates
    (cd "${oh_my_install_dir}" && git repack -a -d -f --depth=1 --window=1)
fi

# Add the Dev Containers theme (scripts/devcontainers.theme.sh), the default one
mkdir -p "${oh_my_install_dir}/custom/themes/devcontainers"
cp -f "${FEATURE_DIR}/scripts/devcontainers.theme.sh" "${oh_my_install_dir}/custom/themes/devcontainers/devcontainers.theme.sh"

# Add the .bashrc template, the previous one is kept (as the official script does)
if [ "${INSTALL_OH_MY_BASH_CONFIG}" = "true" ]; then
    if ! grep -qF 'oh-my-bash.sh' "${user_rc_file}" 2>/dev/null; then
        [ -f "${user_rc_file}" ] && cp "${user_rc_file}" "${user_rc_file}.pre-oh-my-bash"
        cp "${template_path}" "${user_rc_file}"
    fi
    sed -i -e "s/^OSH_THEME=.*/OSH_THEME=\"${OH_MY_BASH_THEME}\"/" "${user_rc_file}"
    # No bi-weekly update check at the start of the shells (the version is the one of the image)
    sed -i -e 's/^# DISABLE_AUTO_UPDATE="true"/DISABLE_AUTO_UPDATE="true"/' "${user_rc_file}"
    chown "${USERNAME}:${group_name}" "${user_rc_file}"
    [ -f "${user_rc_file}.pre-oh-my-bash" ] && chown "${USERNAME}:${group_name}" "${user_rc_file}.pre-oh-my-bash"
fi
chown -R "${USERNAME}:${group_name}" "${oh_my_install_dir}"

# Copy to root, as common-utils does for Oh My Zsh!
if [ "${user_home}" != "/root" ]; then
    rm -rf /root/.oh-my-bash
    cp -rf "${oh_my_install_dir}" /root
    chown -R root:root /root/.oh-my-bash
    if [ "${INSTALL_OH_MY_BASH_CONFIG}" = "true" ]; then
        [ -f /root/.bashrc ] && [ ! -f /root/.bashrc.pre-oh-my-bash ] && cp /root/.bashrc /root/.bashrc.pre-oh-my-bash
        cp -f "${user_rc_file}" /root/.bashrc
        chown root:root /root/.bashrc
    fi
fi

echo "Done!"
