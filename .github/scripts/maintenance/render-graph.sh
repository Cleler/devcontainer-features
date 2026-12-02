#!/usr/bin/env bash
# Renders the Excalidraw dependency graph to SVG (utils/internal-dependencies/graph/), from the root of the repository.
# Needs Node.js 22+ and a Chrome, Chromium, Edge or Firefox (EXCALIDRAW_BROWSER_PATH to point at one); the runners of GitHub have Chrome.
# The version of the CLI is pinned: the SVG must not change from one run to the other.
set -euo pipefail

dir=utils/internal-dependencies/graph
npx -y @excalidraw/cli@1.1.2 render "${dir}/DEPENDENCY-GRAPH.excalidraw" --out "${dir}/DEPENDENCY-GRAPH.svg" > /dev/null
