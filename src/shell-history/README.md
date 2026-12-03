
# Shell History (shell-history)

Keeps the history of bash and zsh across the rebuilds of a devcontainer, with one history per project, and installs Atuin (Ctrl-R and the up arrow) on top of it

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/shell-history:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| maxHistorySize | Number of history entries kept, in memory and in the history file, or 'unlimited'. | string | unlimited |
| installAtuin | Install Atuin, a shell history kept in a SQLite database, and enable it in bash and zsh. Its data and its configuration are kept in the history volume. | boolean | true |
| atuinVersion | Version of Atuin to install (for instance '18.23.0'), or 'latest'. Only used when installAtuin is true. | string | latest |

## Requirements

Nothing to add: the history lives in a Docker named volume, which Docker creates by itself (it works on GitHub
Codespaces too, unlike a bind-mount of a host folder).

## How it works

- The volume is named `shell-history-<project folder>-<id>` and mounted on `/mnt/shell-history`: the name of the folder
  of the project, so that you recognise it, and the `${devcontainerId}` of Dev Containers (computed from the path of the
  folder, stable across rebuilds), so that two projects whose folders have the same name don't share a history.
  **Each project has its own history**, kept across rebuilds (a rebuild of the same project gets its volume back).
  List them with `docker volume ls --filter name=shell-history-`, remove one with `docker volume rm <name>`.
- When the container is created, a script run as the remote user (`postCreateCommand`) hands the volume to that user and
  points the shells at it, with a block it writes in the shell's startup file (replaced if it runs again):
  - **bash**: `HISTFILE=/mnt/shell-history/.bash_history`, `HISTSIZE` and `HISTFILESIZE` set to `maxHistorySize` (`-1`, no limit, by default), and
    `history -a` in `PROMPT_COMMAND` so that each command is written when it is run, not only when the shell exits;
  - **zsh** (when installed): `HISTFILE=/mnt/shell-history/.zsh_history`, `HISTSIZE` and `SAVEHIST` set to `maxHistorySize` (a very large value, `1000000000`, by default: zsh has no "unlimited") and `INC_APPEND_HISTORY`;
- Only bash and zsh are handled: they are the two shells of the official Dev Containers images.
- The feature is installed after `common-utils`, so that zsh, if you ask it as the default shell, is there.

## Atuin

By default (`installAtuin`), [Atuin](https://atuin.sh) is installed too: it takes over Ctrl-R and the up arrow with a search in a SQLite
database that knows the directory, the exit code and the duration of each command.

- **Installed from its releases** (the static build, which runs on glibc and on Alpine alike; `atuinVersion` picks a version, `latest` by default), in `/usr/local/bin`.
  The packages of the distributions are not used: the one of Alpine is old, and an old Atuin refuses a configuration written for a recent one.
- **Its data and its configuration are in the volume**, so they are kept across the rebuilds and are the ones of the project, like the history of the shells: when the container
  is created, `~/.local/share/atuin` and `~/.config/atuin` become links to `/mnt/shell-history/atuin/data` and `/mnt/shell-history/atuin/config`.
  A `~/.config/atuin` that already exists with content (for instance mounted from the host) is left as it is.
- **The configuration** is the default one of Atuin plus a few settings, written the first time in `config.toml` of the volume (and never written again, so your edits stay):
  `style = "full"`, `search_mode = "daemon-fuzzy"`, `enter_accept = true`, `[sync] records = true` and the daemon enabled with `autostart`. There is no theme.
- **Atuin and the history of the shells are two separate histories.** Atuin records each command with the hooks it adds to the shell (`eval "$(atuin init bash)"`,
  `zsh` too, in a block of the startup file written after the one of the history), in its database; bash and zsh keep writing their own history file, which `history` and
  the shell still read. Nothing synchronises the two afterwards. The first time, the history of bash and zsh that the volume already has is imported in Atuin (once: a marker is left in the volume).
- **The key to synchronise the history between machines** (`atuin login`) is in the data, in the volume of the project: log in in each project, or copy the key.
- Set `installAtuin` to `false` to keep only the history of the shells.

## Supported distributions

Any distribution with `bash`, on any user (`root` included). On Alpine, `sudo` is used to hand the volume over to a user
that isn't root: the Dev Containers base images have it.

## Limits

- By default **nothing is limited**: the history keeps growing. Set `maxHistorySize` (a number) to cap it.
- Removing the volume deletes the history of the project, Atuin's included.
- A history is the one of a **folder**: the same project cloned in two folders has two histories.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.1.0 | Install Atuin (`installAtuin`, `atuinVersion`), with its data and its configuration in the history volume |
| 1.0.1 | shell-history: the volume is named after the project folder, then the devcontainerId<br>shell-history: no limit on the history by default<br>shell-history: bash and zsh only (the two shells of the official Dev Containers images) |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/shell-history/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
