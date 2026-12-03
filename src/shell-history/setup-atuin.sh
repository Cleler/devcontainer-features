#!/bin/sh
#
# Run as the remote user by setup-volume.sh (postCreateCommand) when Atuin is installed: keeps the data and the configuration
# of Atuin in the history volume, writes the default configuration of the feature if there is none, imports the history that
# the volume already has the first time, and enables Atuin in bash and zsh. Safe to run again.

set -e

VOLUME="${SHELL_HISTORY_VOLUME:-/mnt/shell-history}"
ATUIN_DIR="${VOLUME}/atuin"
CONFIG_DIR="${ATUIN_DIR}/config"
DATA_DIR="${ATUIN_DIR}/data"
# Where Atuin looks for them
CONFIG_LINK="${XDG_CONFIG_HOME:-${HOME}/.config}/atuin"
DATA_LINK="${XDG_DATA_HOME:-${HOME}/.local/share}/atuin"
BEGIN="# >>> atuin >>>"
END="# <<< atuin <<<"

echo "Activating Atuin (user: $(id -un))"

mkdir -p "${CONFIG_DIR}" "${DATA_DIR}"
# The data holds the key used to encrypt the history when it is synchronised
chmod 700 "${DATA_DIR}"

# Makes $2 a link to the folder $1 of the volume. Returns 1 when $2 is a folder that has to stay as it is (mounted, or with content).
link_folder() {
    if [ -L "${2}" ]; then
        ln -sfn "${1}" "${2}"
    elif [ -d "${2}" ] && [ -z "$(ls -A "${2}")" ]; then
        rmdir "${2}" && ln -s "${1}" "${2}"
    elif [ -e "${2}" ]; then
        echo "${2} already exists and is not empty (a mount?): it is left as it is, and Atuin does not use the history volume for it."
        return 1
    else
        mkdir -p "$(dirname "${2}")"
        ln -s "${1}" "${2}"
    fi
}

# The configuration. Without a file, Atuin writes its own, with the defaults; this one is only what differs from them.
CONFIG_IN_VOLUME=false
if link_folder "${CONFIG_DIR}" "${CONFIG_LINK}"; then
    CONFIG_IN_VOLUME=true
fi
if [ "${CONFIG_IN_VOLUME}" = true ] && [ ! -f "${CONFIG_DIR}/config.toml" ]; then
    cat > "${CONFIG_DIR}/config.toml" << 'CONFIG'
# Written by the shell-history feature, the first time: only what differs from the defaults of Atuin, which are in
# https://docs.atuin.sh/configuration/config/. Edit it freely: it is kept in the history volume, and not written again.

# The whole screen, as the default screen of the editor terminals is small
style = "full"
# The daemon keeps the search fast (a new Atuin is needed, 18.23 or later)
search_mode = "daemon-fuzzy"
# Enter runs the command, Tab puts it on the line to edit it
enter_accept = true

[sync]
records = true

[daemon]
enabled = true
autostart = true
CONFIG
fi

DATA_IN_VOLUME=false
if link_folder "${DATA_DIR}" "${DATA_LINK}"; then
    DATA_IN_VOLUME=true
fi

# The first time, imports the history of the shells that the volume already has (from before Atuin, or from a rebuild
# of a container whose volume was created by an older version of the feature). Atuin and the shells keep separate
# histories, and nothing synchronises them afterwards.
IMPORTED="${DATA_DIR}/.history-imported"
if [ "${DATA_IN_VOLUME}" = true ] && [ ! -f "${IMPORTED}" ]; then
    if [ -s "${VOLUME}/.bash_history" ]; then
        HISTFILE="${VOLUME}/.bash_history" atuin import bash > /dev/null 2>&1 \
            && echo "History of bash imported in Atuin" || echo "(!) The history of bash could not be imported in Atuin."
    fi
    if [ -s "${VOLUME}/.zsh_history" ]; then
        HISTFILE="${VOLUME}/.zsh_history" atuin import zsh > /dev/null 2>&1 \
            && echo "History of zsh imported in Atuin" || echo "(!) The history of zsh could not be imported in Atuin."
    fi
    touch "${IMPORTED}"
fi

# Replaces the block of a file (or adds it): $1 file, $2 content of the block
write_block() {
    file="$1"
    touch "${file}"
    # Removes the previous block, if any
    sed -i "\@^${BEGIN}\$@,\@^${END}\$@d" "${file}"
    {
        echo "${BEGIN}"
        echo "$2"
        echo "${END}"
    } >> "${file}"
}

# At the end of the file (setup-volume.sh has just written its block), as Atuin asks
write_block "${HOME}/.bashrc" 'if command -v atuin > /dev/null 2>&1; then
    eval "$(atuin init bash)"
fi'

if command -v zsh > /dev/null 2>&1 || [ -f "${HOME}/.zshrc" ]; then
    write_block "${HOME}/.zshrc" 'if command -v atuin > /dev/null 2>&1; then
    eval "$(atuin init zsh)"
fi'
fi

echo "Atuin done!"
