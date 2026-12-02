#!/bin/bash

set -e

source dev-container-features-test-lib

check "alpine" test -f /etc/alpine-release
check "gh installed" gh --version
check "gh-extension-installed" bash -c "gh extension list | grep -q dlvhdr/gh-dash"
check "gh-extension-installed-2" bash -c "gh extension list | grep -q github/gh-aw"

reportResults
