#!/bin/bash

set -e

source dev-container-features-test-lib

check "user vscode exists" id vscode
# The test runs as root or as vscode, depending on the image
check "vscode has passwordless sudo" bash -c 'if [ "$(id -u)" = 0 ]; then su vscode -c "sudo -n true"; else sudo -n true; fi'
check "git installed" git --version
check "Oh My Bash! installed for vscode" test -f /home/vscode/.oh-my-bash/oh-my-bash.sh
check "Oh My Bash! installed for root" sudo test -f /root/.oh-my-bash/oh-my-bash.sh
check ".bashrc of vscode loads Oh My Bash!" grep -qF 'oh-my-bash.sh' /home/vscode/.bashrc
check ".bashrc of root loads Oh My Bash!" sudo grep -qF 'oh-my-bash.sh' /root/.bashrc
check "default theme" grep -q '^OSH_THEME="devcontainers"' /home/vscode/.bashrc
check "the devcontainers theme is installed" test -f /home/vscode/.oh-my-bash/custom/themes/devcontainers/devcontainers.theme.sh
check "the prompt is set by the theme" bash -c 'if [ "$(id -u)" = 0 ]; then su vscode -c "bash -ic \"eval \\\"\\\${PROMPT_COMMAND[*]}\\\"; [[ \\\$PS1 == *➜* ]]\""; else bash -ic "eval \"\${PROMPT_COMMAND[*]}\"; [[ \$PS1 == *➜* ]]"; fi'
check "files belong to vscode" bash -c '[ "$(stat -c %U /home/vscode/.oh-my-bash /home/vscode/.bashrc | sort -u)" = vscode ]'
check "shell-history volume mounted" test -d /mnt/shell-history

reportResults
