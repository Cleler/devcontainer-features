
# GitHub CLI (github-cli)

Installs the GitHub CLI. Auto-detects latest version and installs needed dependencies.

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/github-cli:2": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select version of the GitHub CLI, if not latest. | string | latest |
| installDirectlyFromGitHubRelease | - | boolean | true |
| extensions | Comma-separated list of GitHub CLI extensions to install (e.g. 'dlvhdr/gh-dash,github/gh-aw'). | string | - |

## Requirements

> [!WARNING]
> The mount of the token (see "Authentication") uses the paths of a **non-root user named `vscode`** (`/home/vscode/...`). The Dev Containers
> base images (`mcr.microsoft.com/devcontainers/base:*`) have it, and so does the [`common`](../common) feature of this repository, which creates it.

The host file `~/.config/gh/hosts-devcontainer.yml` must exist before the container is created (Docker refuses to bind-mount a missing
path, and a Feature cannot create it for you). It holds the token of the devcontainers, created without touching your own `gh`
configuration (a classic token with the `repo` scope gives access to all your repositories):

```bash
mkdir -p ~/.config/gh
GH_CONFIG_DIR="$(mktemp -d)" bash -c '
  gh auth login --hostname github.com --git-protocol ssh --insecure-storage --with-token &&
  cp "$GH_CONFIG_DIR/hosts.yml" ~/.config/gh/hosts-devcontainer.yml' < token.txt
chmod 600 ~/.config/gh/hosts-devcontainer.yml
```

(or `touch ~/.config/gh/hosts-devcontainer.yml` to start without a token: `GH_TOKEN` still works).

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

## Authentication

- `~/.config/gh/hosts-devcontainer.yml` of the host is bind-mounted on `/home/vscode/.config/gh/hosts.yml`. It is shared by every devcontainer
  using this feature and independent from the host's own `gh` (whose token is in the system keyring, not in `hosts.yml`). The token is in it in
  plain text (`--insecure-storage`): keep it `chmod 600`, and revoke it on GitHub if it leaks. As the file is bind-mounted, `gh` can't replace it
  (a rename over a mount fails): modify it from the host. The feature creates the folder of the mount, owned by `vscode`, so that `gh` can write
  its own files next to it.
- `gh` also reads a `GH_TOKEN` (or `GITHUB_TOKEN`) of the environment by itself, which takes precedence over the file.
- `git` (`push`, `pull`, `clone` over SSH) uses the SSH agent of the host, which Dev Containers forwards through `SSH_AUTH_SOCK`, not this token.
  The GitHub API (pull requests, issues, Actions) does not accept an SSH key: that is why `gh` needs a token.
- The editor extensions of GitHub are the business of [`github-dev`](../github-dev): they sign in by themselves.

## Changelog

| Version | Notes |
| ------- | ----- |
| 2.0.0 | `gh` is authenticated: the host file `~/.config/gh/hosts-devcontainer.yml` is mounted as its `hosts.yml` (moved here from `github-dev`), so it must exist on the host |
| 1.0.0 | Initial version: the official `github-cli` feature (1.1.3), with Alpine (apk) support |

## Source

This feature is taken from [devcontainers/features](https://github.com/devcontainers/features/tree/main/src/github-cli), with the Alpine (apk) support added on top of it, the Copilot-specific VS Code setting (`customizations`) removed, and the mount of the token file (and the creation of its folder) added.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/github-cli/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
