
# Claude Code CLI (claude-code)

Installs the Claude Code CLI globally, after the node feature of this repository (works on Alpine too)

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/claude-code:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|


# Using Claude Code in devcontainers

## Requirements

This feature requires Node.js and npm. They are installed by the `node` feature of this repository, declared in
`dependsOn`: there is nothing to add. The version of Node.js is the default one of the `node` feature. Do not declare `node`
yourself with other options to change it: the options are part of the identity of a feature, so the `node` of `dependsOn`
and yours would both be installed. Declaring `node:1` with no option, as `claude-code` does, is harmless.

## How it works

The script installs the packages of the optional [firewall](#optional-network-firewall) (`iptables`, `ipset`, `jq`, `curl`...) and its script, checks that `node` and `npm` are there, then installs `@anthropic-ai/claude-code` globally with npm.

It is a copy of the official [`claude-code`](https://github.com/anthropics/devcontainer-features/tree/main/src/claude-code)
feature with four changes: it depends on the [`node`](../node) feature of this repository (`dependsOn`) instead of
ordering itself after the official one (`installsAfter`), it no longer installs Node.js itself (the apt, apk, dnf
and yum code of the official `install.sh` is removed: `node` handles those distributions), and it no longer
installs the VS Code extension `anthropic.claude-code` (the `customizations` of the official feature are removed): the
[`claude`](../claude) feature installs it, and its `install.sh` is a bash script (`#!/bin/bash`) instead of sh, as the other features of this
repository.

Why: the official feature only runs after the official `node` feature. With another `node` feature, nothing orders
the installation, and `claude-code` can run before Node.js is there (its own best-effort installation of Node.js
fails on recent Ubuntu). Here `node` is always installed first.

## Optional network firewall

This feature includes a network firewall script that you can optionally enable to restrict outbound traffic to only
essential services (GitHub, npm registry, Anthropic API, etc.). The packages it needs (`iptables`, `ipset`, `jq`, `curl`,
`aggregate`, and a DNS tool) are always installed, but the firewall is not enabled by default. To enable it, add these to
your `devcontainer.json`:

```json
"runArgs": [
    "--cap-add=NET_ADMIN",
    "--cap-add=NET_RAW"
],
"postCreateCommand": "sudo /usr/local/bin/init-firewall.sh"
```

The firewall is initialized when the container starts, blocking all outbound connections except to essential services:
GitHub (API, Git and web), the npm registry, the Anthropic API, Sentry.io and Statsig. It uses `iptables` and `ipset` to
build a whitelist of allowed domains and IP addresses, allow the established connections and the outbound DNS and SSH,
and block everything else. To allow other domains, modify the script at `/usr/local/bin/init-firewall.sh`.
Unlike the official script, a domain that does not resolve (`statsig.anthropic.com` no longer does) is skipped with a
warning instead of stopping the firewall.
There is no `aggregate` package on Alpine (only `aggregate6`, in the testing repository of edge, not in the stable releases):
it is not installed there, and the script then keeps only the IPv4 ranges of GitHub, without duplicates, itself. Before,
the installation of all the packages of the firewall failed on Alpine because of that missing package.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.1.4 | Run the install scripts of claude, claude-code and claude-plugin-devcontainer in bash ([0e5aa7e](https://github.com/Cleler/devcontainer-features/commit/0e5aa7e6c63012712e064c7713e7d4f4f6844784)) |
| 1.1.3 | Install the packages of the firewall of claude-code on Alpine ([c25b973](https://github.com/Cleler/devcontainer-features/commit/c25b97307313a2cae960242f52fe4bb4b786c33e)) |
| 1.1.2 | claude-code no longer installs the VS Code extension ([cbb40d2](https://github.com/Cleler/devcontainer-features/commit/cbb40d243f70210155aed06d707553cf401655fc)) |
| 1.1.1 | Skip the domains of the firewall that don't resolve ([32c09ce](https://github.com/Cleler/devcontainer-features/commit/32c09ce0cd8e622fa46b07022837d0b151c8b279))<br>Add the optional network firewall of the official claude-code 1.0.5 ([6a705a7](https://github.com/Cleler/devcontainer-features/commit/6a705a7e2e01e7435de97129c236ccd6082f803e)) |
| 1.1.0 | Add docker-outside-of-docker, and bump the other features to 1.1.0 |
| 1.0.0 | Initial version |

## Source

This feature is taken from [anthropics/devcontainer-features](https://github.com/anthropics/devcontainer-features/tree/main/src/claude-code).


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/claude-code/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
