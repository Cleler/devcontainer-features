#!/bin/bash

set -e

source dev-container-features-test-lib

check "gh installed" gh --version
check "gh is in /usr/bin" test -x /usr/bin/gh

reportResults
