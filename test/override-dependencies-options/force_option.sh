#!/bin/bash

# Scenario 'force_option': an option the user gave to a feature (installZsh=false) is overridden by a rule.
# The image has no zsh: without the rule the feature would not install it.

set -e

source dev-container-features-test-lib

check "zsh is installed (installZsh forced to true)" bash -c 'command -v zsh'

reportResults
