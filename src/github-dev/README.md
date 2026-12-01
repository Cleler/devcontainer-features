
# GitHub Development Environment (github-dev)

GitHub CLI (gh) and GitHub VS Code platform extensions (Pull Requests & Issues, GitHub Actions).

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/github-dev:1": {}
}
```



## Customizations

### VS Code Extensions

- `github.vscode-pull-request-github`
- `github.vscode-github-actions`

## Requirements

> [!WARNING]
> This feature expects a **non-root user named `vscode`, with `sudo`** (its paths are `/home/vscode/...`). The Dev Containers
> base images (`mcr.microsoft.com/devcontainers/base:*`) have it, and so does the [`common`](../common) feature of this repository, which creates it.

The host file must exist before the container is created (Docker refuses to bind-mount a missing path, and a Feature cannot
create it for you). It holds the token of the devcontainers, created without touching your own `gh` configuration (a classic token
with the `repo` scope gives access to all your repositories):

```bash
mkdir -p ~/.config/gh
GH_CONFIG_DIR="$(mktemp -d)" bash -c '
  gh auth login --hostname github.com --git-protocol ssh --insecure-storage --with-token &&
  cp "$GH_CONFIG_DIR/hosts.yml" ~/.config/gh/hosts-devcontainer.yml' < token.txt
chmod 600 ~/.config/gh/hosts-devcontainer.yml
```

(or `touch ~/.config/gh/hosts-devcontainer.yml` to start without a token, `GH_TOKEN` still works).

Depends on the [github-cli](../github-cli) feature of this repository, which installs `gh` (and supports Alpine). To choose the
version of `gh` or to install extensions of `gh`, set the options of `github-cli` in your `devcontainer.json`: they apply to the
copy installed by this feature.

```json
{
  "features": {
    "ghcr.io/Cleler/devcontainer-features/github-dev:1": {},
    "ghcr.io/Cleler/devcontainer-features/github-cli:1": { "version": "2.50.0" }
  }
}
```

## How it works

- `gh` comes from `github-cli`, installed first (`dependsOn`).
- `~/.config/gh/hosts-devcontainer.yml` of the host is bind-mounted on `/home/vscode/.config/gh/hosts.yml`. It is shared by every devcontainer
  using this feature and independent from the host's own `gh` (whose token is in the system keyring, not in `hosts.yml`). The
  token is in it in plain text (`--insecure-storage`): keep it `chmod 600`, and revoke it on GitHub if it leaks.
  As the file is bind-mounted, `gh` can't replace it (a rename over a mount fails): modify it from the host.
- `/etc/profile.d/gh-auth.sh` authenticates `gh` on shell startup when `GH_TOKEN` or `GITHUB_TOKEN` is set, unless it is already authenticated.
- The editor extensions `github.vscode-pull-request-github` and `github.vscode-github-actions` are installed. Both exist on
  [Open VSX](https://open-vsx.org), so they also install in VSCodium.

### SSH agent

The SSH agent of the host (forwarded by Dev Containers through `SSH_AUTH_SOCK`) is used by `git` for `push`, `pull` and `clone`
over SSH. The GitHub API (pull requests, issues, Actions) does not accept an SSH key: `gh` needs a token for it.

## What differs from the official feature

- `gh` is not downloaded by this feature any more: `github-cli` installs it (so it is in `/usr/bin`, not `/usr/local/bin`).
  The `ghVersion` option is gone: use the `version` option of `github-cli`.
- `github.remotehub` and `ms-vscode.remote-repositories` are removed from the extensions: they are Microsoft extensions that are not
  published on Open VSX, so VSCodium can't install them.
- The `hosts.yml` mount and the creation of its directory (owned by `vscode`, not by root) are ours.
- The Copilot extensions are not part of this feature.
- The scripts keep the header of the official feature (LGPL-3.0-or-later).

## Supported distributions

The same as `github-cli`: Debian/Ubuntu (`apt`) and Alpine (`apk`).

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.0.0 | Initial version: the official `github-dev` feature (1.0.7), based on our `github-cli` (Alpine support), without Copilot nor the extensions missing from Open VSX |

## Source

This feature is taken from [helpers4/devcontainer](https://github.com/helpers4/devcontainer/tree/main/src/github-dev), with `gh` installed by our `github-cli` feature.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/github-dev/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
