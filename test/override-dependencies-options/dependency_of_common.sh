#!/bin/bash

# Scenario 'dependency_of_common': the options of the dependencies of the common feature, which cannot be given by the user
# (common-utils and shell-history are pulled by its dependsOn).

set -e

source dev-container-features-test-lib

check "zsh is installed (common-utils: installZsh forced to true)" bash -c 'command -v zsh'
check "Oh My Zsh is installed for vscode (common-utils: installOhMyZsh forced to true)" test -d /home/vscode/.oh-my-zsh
check "the history is capped (shell-history: maxHistorySize forced to 10000)" bash -c '[ "$(cat /usr/local/share/shell-history/max-history-size)" = 10000 ]'

reportResults
