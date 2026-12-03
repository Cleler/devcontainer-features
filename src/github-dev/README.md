
# GitHub Dev (github-dev)

GitHub CLI (gh) and the GitHub extensions of the editor (Pull Requests & Issues, GitHub Actions).

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/github-dev:2": {}
}
```



## Customizations

### VS Code Extensions

- `github.vscode-pull-request-github`
- `github.vscode-github-actions`

## Requirements

Nothing on the host. Depends on the [github-cli](../github-cli) feature of this repository, which installs `gh` (and supports Alpine),
in its default version and without extensions of `gh`. Do not declare `github-cli` yourself with other options (a version,
extensions) to change that: the options are part of the identity of a feature, so the `github-cli` of `dependsOn` and yours
would both be installed.

## How it works

- `gh` comes from `github-cli`, installed first (`dependsOn`).
- The editor extensions `github.vscode-pull-request-github` and `github.vscode-github-actions` are installed. Both exist on
  [Open VSX](https://open-vsx.org), so they also install in VSCodium.

## Authentication

This feature authenticates nothing: it is three separate things.

- **The two extensions** (Pull Requests, Actions) use the GitHub sign-in of the editor, not `gh`. **Sign in once on each of the two
  extensions** (each has its own session): the editor keeps the sessions on your machine, so the sign-in holds across the rebuilds
  and across the different devcontainers of the same machine (checked with VSCodium and the dev-containers-oss extension).
- **`git`** (`push`, `pull`, `clone` over SSH) uses the SSH agent of the host, which Dev Containers forwards through `SSH_AUTH_SOCK`.
- **`gh`** (pull requests, issues, Actions from the command line) is not authenticated by the SSH agent: the GitHub API does not
  accept an SSH key (`git_protocol: ssh` in the configuration of `gh` is only about the remotes of `git`). Run `gh auth login`
  in the container, or give it a token with `GH_TOKEN` (or `GITHUB_TOKEN`), for instance in `remoteEnv`.

## Supported distributions

The same as `github-cli`: Debian/Ubuntu (`apt`) and Alpine (`apk`).

## Changelog

| Version | Notes |
| ------- | ----- |
| 2.0.0 | `gh` is no longer authenticated by the feature: the host file `hosts-devcontainer.yml` is not mounted any more (so it is no longer required), and the feature no longer expects the user `vscode`. Use `gh auth login` or `GH_TOKEN` |
| 1.0.1 | Make github-dev an independent feature, without the gh-auth script ([628d921](https://github.com/Cleler/devcontainer-features/commit/628d92103b8e6190245d80ac711c7ce572e45c29)) |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/github-dev/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
