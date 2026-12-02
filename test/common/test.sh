#!/bin/bash

set -e

source dev-container-features-test-lib

check "user vscode exists" id vscode
check "vscode has uid 1000" bash -c '[ "$(id -u vscode)" = 1000 ]'
check "vscode is a sudoer" test -f /etc/sudoers.d/vscode
check "git installed" git --version
check "Oh My Bash! installed for vscode" test -f /home/vscode/.oh-my-bash/oh-my-bash.sh
check "Oh My Bash! installed for root" test -f /root/.oh-my-bash/oh-my-bash.sh
check ".bashrc of vscode loads Oh My Bash!" grep -qF 'oh-my-bash.sh' /home/vscode/.bashrc
check ".bashrc of root loads Oh My Bash!" grep -qF 'oh-my-bash.sh' /root/.bashrc
check "default theme" grep -q '^OSH_THEME="devcontainers"' /home/vscode/.bashrc
check "the devcontainers theme is installed" test -f /home/vscode/.oh-my-bash/custom/themes/devcontainers/devcontainers.theme.sh
check "the prompt is set by the theme" su vscode -c 'bash -ic "eval \"\${PROMPT_COMMAND[*]}\"; [[ \$PS1 == *➜* ]]"'
check "files belong to vscode" bash -c '[ "$(stat -c %U /home/vscode/.oh-my-bash /home/vscode/.bashrc | sort -u)" = vscode ]'
check "shell-history volume mounted" test -d /mnt/shell-history

reportResults
