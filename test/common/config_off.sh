#!/bin/bash

set -e

source dev-container-features-test-lib

check "Oh My Bash! cloned for vscode" test -f /home/vscode/.oh-my-bash/oh-my-bash.sh
check "Oh My Bash! cloned for root" sudo test -f /root/.oh-my-bash/oh-my-bash.sh
check ".bashrc of vscode untouched" bash -c '! grep -qF oh-my-bash.sh /home/vscode/.bashrc'
check ".bashrc of root untouched" sudo bash -c '! grep -qF oh-my-bash.sh /root/.bashrc'

reportResults
