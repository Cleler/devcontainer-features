#!/bin/bash

# Scenario 'no_match': a rule for another version (:9) of the feature does not apply to the version that is installed (2.x).

set -e

source dev-container-features-test-lib

check "zsh is NOT installed (the rule is for another version)" bash -c '! command -v zsh'

reportResults
