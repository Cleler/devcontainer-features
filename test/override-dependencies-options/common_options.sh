#!/bin/bash

# Scenario 'common_options': the options of common itself, whose sh install.sh runs main.sh with bash, are overridden too.

set -e

source dev-container-features-test-lib

check "the theme of common is the one of the rule" grep -q '^OSH_THEME="agnoster"' /home/vscode/.bashrc

reportResults
