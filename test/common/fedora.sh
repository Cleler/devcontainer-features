#!/bin/bash

set -e

source dev-container-features-test-lib

check "fedora" grep -qi fedora /etc/os-release
check "user vscode exists" id vscode
check "git installed" git --version
check "Oh My Bash! installed" test -f /home/vscode/.oh-my-bash/oh-my-bash.sh

reportResults
