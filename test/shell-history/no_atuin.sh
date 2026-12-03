#!/bin/bash

# Scenario 'no_atuin': the option installAtuin is false.

set -e

source dev-container-features-test-lib

check "atuin is not installed" bash -c '! command -v atuin'
check "the bashrc has no atuin block" bash -c '! grep -q ">>> atuin >>>" "$HOME/.bashrc"'
check "no atuin folder in the volume" bash -c '! test -e /mnt/shell-history/atuin'
check "the history of bash is still kept" bash -ic 'history -s shell_history_marker; history -a; grep -q shell_history_marker /mnt/shell-history/.bash_history'

reportResults
