#!/bin/bash

set -e

source dev-container-features-test-lib

check "alpine" test -f /etc/alpine-release
check "gh installed" gh --version
check "gh is /usr/bin/gh" test -x /usr/bin/gh
check "man page" test -f /usr/share/man/man1/gh.1

reportResults
