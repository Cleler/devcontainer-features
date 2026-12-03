#!/bin/bash

# Scenario 'most_specific': a rule with a version (:2) wins over a rule without version, written for the same option.

set -e

source dev-container-features-test-lib

check "zsh is installed (the rule for :2 wins over the one without version)" bash -c 'command -v zsh'

reportResults
