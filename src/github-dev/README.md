
# GitHub Dev (github-dev)

The GitHub extensions of the editor (Pull Requests & Issues, GitHub Actions), with the GitHub CLI of the github-cli feature.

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

Nothing of its own. It depends on the [github-cli](../github-cli) feature of this repository, which installs `gh` and authenticates it with a token
file of the host: see its Requirements (the host file `~/.config/gh/hosts-devcontainer.yml` must exist, and the user is `vscode`). Do not declare
`github-cli` yourself with other options (a version, extensions) to change the `gh` of this feature: the options are part of the identity of a feature,
so the `github-cli` of `dependsOn` and yours would both be installed.

## How it works

The feature brings the two extensions of the editor, `github.vscode-pull-request-github` and `github.vscode-github-actions`. Both exist on
[Open VSX](https://open-vsx.org), so they also install in VSCodium. The CLI (`gh`) and its authentication are the business of `github-cli`.

## Authentication of the extensions

The two extensions use the GitHub sign-in of the editor, not the token of `gh`. **Sign in once on each of the two extensions** (each has its own
session): the editor keeps the sessions on your machine, so the sign-in holds across the rebuilds and across the different devcontainers of the same
machine (checked with VSCodium and the dev-containers-oss extension).

## Supported distributions

The same as `github-cli`: Debian/Ubuntu (`apt`) and Alpine (`apk`).

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.0.2 | github-dev only brings the two GitHub extensions of the editor ([d6b59f7](https://github.com/Cleler/devcontainer-features/commit/d6b59f71fa83f164894e7465fe329a7c4a938885)) |
| 1.0.1 | Make github-dev an independent feature, without the gh-auth script ([628d921](https://github.com/Cleler/devcontainer-features/commit/628d92103b8e6190245d80ac711c7ce572e45c29)) |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/github-dev/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
