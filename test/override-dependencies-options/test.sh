#!/bin/bash

# This test file will be executed against an auto-generated devcontainer.json that includes the
# 'override-dependencies-options' Feature with no rule, on every image of the CI matrix.
#
# For more information, see: https://github.com/devcontainers/cli/blob/main/docs/features/test.md

set -e

source dev-container-features-test-lib

check "the hook is installed" test -f /usr/local/share/override-dependencies-options/hook.sh
check "the rules file is there, and empty" bash -c 'test -f /usr/local/share/override-dependencies-options/rules && ! test -s /usr/local/share/override-dependencies-options/rules'
check "BASH_ENV points at the hook" bash -c '[ "$BASH_ENV" = /usr/local/share/override-dependencies-options/hook.sh ]'
check "the hook does nothing outside an installation" bash -c '[ "$(bash -c "echo ok")" = ok ]'
check "the hook leaves no variable behind" bash -c 'bash -c "echo \${__ODO_DONE:-unset}" | grep -qx unset'

reportResults
