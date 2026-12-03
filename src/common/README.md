
# Common (common)

A base for a development container: the non-root user vscode with sudo, git, Oh My Bash! and a shell history kept across rebuilds, on Debian/Ubuntu, RedHat/Fedora/Rocky and Alpine

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/common:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| installOhMyBash | Install Oh My Bash! and its .bashrc template? | boolean | true |
| installOhMyBashConfig | Allow installing the default dev container .bashrc template? | boolean | true |
| ohMyBashTheme | Oh My Bash! theme to use (e.g., 'devcontainers', 'font', 'agnoster', 'powerline'). | string | devcontainers |

## Requirements

None: the feature creates the user it needs. `install.sh` installs `bash` on Alpine if it is missing, as `common-utils` does.

The `install.sh` stays a short `sh` script (on a bare Alpine image there is no bash yet when it runs): it then runs `main.sh` with bash (`exec /bin/bash`), as
`common-utils` does. The options are read in `main.sh`, so they are evaluated in bash at the end, like those of `common-utils`: **the options of `common` can be overridden
when it is a dependency**, by anything that forces the options of a feature in the bash scripts of an installation.

## How it works

The feature only brings other features together (`dependsOn`), and adds Oh My Bash!:

- [`common-utils`](https://github.com/devcontainers/features/tree/main/src/common-utils): the non-root user **`vscode`** (UID/GID 1000) with passwordless `sudo`, and the usual command line utilities. Zsh and Oh My Zsh! are not installed.
- [`git`](https://github.com/devcontainers/features/tree/main/src/git): the latest `git`, from the distribution (no PPA).
- [`shell-history`](../shell-history): the history of the shells, kept across rebuilds, one per project.
- **Oh My Bash!**, added the way `common-utils` adds Oh My Zsh!: [oh-my-bash](https://github.com/ohmybash/oh-my-bash) is cloned in `~/.oh-my-bash` of `vscode` and `root`,
  and its `.bashrc` template (with the `devcontainers` theme, no automatic update check) replaces their `.bashrc`, the previous one being kept as `.bashrc.pre-oh-my-bash`.
  With `installOhMyBashConfig` set to `false` only the clone is done: your `.bashrc` is left alone and does not load Oh My Bash! by itself.
  The block of `shell-history` is added to the `.bashrc` when the container is created, after this one.

The options of `common-utils` and `git` are the ones set by this feature. Declaring one of them yourself with other options would install a second copy with those options (the options are part of the identity of a feature; the same options are harmless). If you need other options, do not use `common`: declare the features you need yourself.

The files follow the structure of `common-utils`: `install.sh` (makes sure `bash` is there, then runs `main.sh`), `main.sh` (the work) and `scripts/` (what is installed:
the `devcontainers` theme). There is no `bin/`, as no command is installed.

### The `devcontainers` theme

`scripts/devcontainers.theme.sh` is an Oh My Bash! theme, installed in `~/.oh-my-bash/custom/themes/devcontainers`. It is the prompt that `common-utils` gives to bash
(`user ➜ directory (branch) 
# Common (common)

A base for a development container: the non-root user vscode with sudo, git, Oh My Bash! and a shell history kept across rebuilds, on Debian/Ubuntu, RedHat/Fedora/Rocky and Alpine

## Example Usage

```json
"features": {
    "#{Registry}/#{Namespace}/common:#{Version}": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| installOhMyBash | Install Oh My Bash! and its .bashrc template? | boolean | true |
| installOhMyBashConfig | Allow installing the default dev container .bashrc template? | boolean | true |
| ohMyBashTheme | Oh My Bash! theme to use (e.g., 'devcontainers', 'font', 'agnoster', 'powerline'). | string | devcontainers |
#{Customizations}
, the arrow turning red when the last command failed), as the `devcontainers` theme of `common-utils` does for Oh My Zsh!.
`git config devcontainers-theme.hide-status 1` hides the branch and `devcontainers-theme.show-dirty 1` shows a `✗` when the repository is dirty (the same settings).
Unlike the theme of `common-utils`, it doesn't set the title of the terminal.

## Supported distributions

The same as `common-utils`: Debian/Ubuntu, RedHat Enterprise Linux, Fedora, RockyLinux and Alpine Linux.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/common/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
