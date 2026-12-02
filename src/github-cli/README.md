
# GitHub CLI (github-cli)

Installs the GitHub CLI. Auto-detects latest version and installs needed dependencies.

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/github-cli:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select version of the GitHub CLI, if not latest. | string | latest |
| installDirectlyFromGitHubRelease | - | boolean | true |
| extensions | Comma-separated list of GitHub CLI extensions to install (e.g. 'dlvhdr/gh-dash,github/gh-aw'). | string | - |

## OS Support

This Feature should work on recent versions of Debian/Ubuntu-based distributions with the `apt` package manager installed, and on Alpine with the `apk` package manager.

`bash` is required to execute the `install.sh` script (`mcr.microsoft.com/devcontainers/base:alpine` has it, a bare `alpine` image doesn't).

## How it works

On Alpine (this is what differs from the official feature):

- with `installDirectlyFromGitHubRelease` (the default), the `.tar.gz` archive of the release is downloaded from GitHub (there is no `.deb` for `apk`) and `gh` is installed in `/usr/bin`, like the `.deb` does. `version` works as in the official feature;
- with `installDirectlyFromGitHubRelease` set to `false`, `gh` comes from the Alpine package `github-cli`. `version` is then matched against the versions of the Alpine repositories (`2.40` matches `2.40.x`), so it can only be a version that your Alpine release packages;
- `git`, `curl`, `tar`, GNU `grep` and `coreutils` are installed (the version lookup needs them, busybox lacks `grep -P` and `sort -V`);
- the extensions are installed for the non-root user with busybox `su` (no `--login` / `--whitelist-environment`), which keeps the environment, so `GH_TOKEN` / `GITHUB_TOKEN` are still forwarded.

## Extensions

If you set the `extensions` option, the feature will install each comma-separated entry. Extensions are installed for the most appropriate non-root user (based on `USERNAME` / `_REMOTE_USER`), with a fallback to `root`.

Private extensions can be installed when `GH_TOKEN` or `GITHUB_TOKEN` is available during feature installation. The token is forwarded to the selected non-root user and used through the GitHub CLI Git credential helper.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.0.0 | Initial version: the official `github-cli` feature (1.1.3), with Alpine (apk) support |

## Source

This feature is taken from [devcontainers/features](https://github.com/devcontainers/features/tree/main/src/github-cli), with the Alpine (apk) support added on top of it, and the Copilot-specific VS Code setting (`customizations`) removed.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/github-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
