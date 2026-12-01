#!/bin/bash

set -e

source dev-container-features-test-lib

check "alpine" test -f /etc/alpine-release
check "gh installed" gh --version
check "gh-auth.sh profile.d script" test -r /etc/profile.d/gh-auth.sh

reportResults
