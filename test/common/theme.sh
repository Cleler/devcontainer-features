#!/bin/bash

set -e

source dev-container-features-test-lib

check "theme set" grep -q '^OSH_THEME="agnoster"' /home/vscode/.bashrc
check "theme set for root" sudo grep -q '^OSH_THEME="agnoster"' /root/.bashrc

reportResults
