#!/bin/bash

set -e

source dev-container-features-test-lib

check "user vscode exists" id vscode
check "git installed" git --version
check "Oh My Bash! not installed" bash -c '[ ! -e /home/vscode/.oh-my-bash ]'
check "shell-history volume mounted" test -d /mnt/shell-history

reportResults
