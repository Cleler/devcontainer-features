#!/bin/bash

# On Alpine, a partial version ('24') is resolved among the releases that have a musl build (see install.sh), never a
# release that the mirror lists without one.

set -e

source dev-container-features-test-lib

check "node 24 is installed" bash -c "node --version | grep -q '^v24\.'"
check "node runs" node -e "console.log(process.version)"

reportResults
