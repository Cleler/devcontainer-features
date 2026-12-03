#!/bin/bash

# Scenario 'hosts_mount': the host file hosts-devcontainer.yml is mounted as the hosts.yml of gh, in a folder that belongs to vscode.

set -e

source dev-container-features-test-lib

check "hosts.yml is mounted" test -f /home/vscode/.config/gh/hosts.yml
check "~/.config/gh belongs to vscode" bash -c '[ "$(stat -c %U /home/vscode/.config/gh)" = vscode ]'

reportResults
