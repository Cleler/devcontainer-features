#!/bin/bash

set -e

source dev-container-features-test-lib

check "hosts.yml is mounted" test -f /home/vscode/.config/gh/hosts.yml
check "~/.config/gh belongs to vscode" bash -c '[ "$(stat -c %U /home/vscode/.config/gh)" = vscode ]'

reportResults
