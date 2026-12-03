#!/bin/bash

# Scenario 'atuin_version': the option atuinVersion is applied.

set -e

source dev-container-features-test-lib

check "the version of atuin is the one asked" bash -c 'atuin --version | grep -q "atuin 18.23.0"'

reportResults
