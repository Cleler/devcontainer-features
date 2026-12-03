
# Override the options of the dependencies (override-dependencies-options)

Overrides the options of the features that other features depend on (dependsOn), which devcontainer.json cannot do. List it first in overrideFeatureInstallOrder.

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/override-dependencies-options:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|


## Why

A feature can depend on another one (`dependsOn`) with options of its own (`common` depends on `common-utils` with `installZsh: false`, and on
`shell-history`). The options of a dependency can't be changed from your `devcontainer.json`: declaring the dependency yourself with other options
makes it **another** feature, so both are installed. This feature overrides them, for the features that are installed because of a `dependsOn`
as well as for the ones you declare.

## Usage

```jsonc
"features": {
    "ghcr.io/Cleler/devcontainer-features/common:1": {},
    "ghcr.io/Cleler/devcontainer-features/override-dependencies-options:1": {
        "ghcr.io/devcontainers/features/common-utils:2/installZsh": true,
        "ghcr.io/devcontainers/features/common-utils:2/installOhMyZsh": true,
        "ghcr.io/Cleler/devcontainer-features/shell-history:1/maxHistorySize": "10000"
    }
},
// Required: the feature has to be installed first
"overrideFeatureInstallOrder": [
    "ghcr.io/Cleler/devcontainer-features/override-dependencies-options"
]
```

A rule is an option of this feature, written `<reference>[:<version>]/<option>`:

- **the reference** is the one of the feature, as it is written in the `dependsOn` (or in your `devcontainer.json`): the registry and the path, without the version. The case does
  not matter. A feature of the same name in another registry is not touched, and a local feature (`./something`) can't be targeted;
- **the version** is optional and is the beginning of the version of the feature: `:2` for every `2.x.x`, `:2.7` for `2.7.x`, `:2.7.2` for this one. With no version, the rule
  applies to every version. When several rules are for the same option, the most precise version wins (`:2.7` before `:2` before none);
- **the option** is one that the feature declares. A rule for an option that the feature doesn't declare is ignored.

The value is a string or a boolean, as for any option.

## How it works

- The CLI writes every option it is given, declared or not, as an environment variable of the feature it installs (the name is made of the reference, the version and the option:
  `ghcr.io/devcontainers/features/common-utils:2/installZsh` becomes `GHCR_IO_DEVCONTAINERS_FEATURES_COMMON_UTILS_2_INSTALLZSH`). This feature declares no option of its own, so
  everything it is given is a rule. `install.sh` keeps the rules, and installs a hook.
- The hook is read by **every bash script that starts after this feature** (`BASH_ENV`, set by the `containerEnv` of the feature, which is active during the installation of the next features).
  The CLI runs each feature from its own folder, with a generated script that says its reference and its version: when the hook finds a rule for that feature, it exports the new
  value of the option, before `install.sh` reads it. The options are exported after the CLI has written the ones of the feature, which is why a simple variable set earlier would
  be overwritten.
- That is why the feature has to be **the first one installed**: `overrideFeatureInstallOrder`.
- Each override is written in the log of the build, with the previous value (`[override-dependencies-options] ...`). Look for these lines when a rule seems to do nothing.

## Limits

- **Only bash.** A script that starts with `#!/bin/sh` and never starts bash does not read the hook. `common-utils` and `common` are in this case only in appearance: their `install.sh`
  is a short `sh` script that runs `main.sh` with bash, which reads the options, so they can be overridden. Of the 28 official features, all but `common-utils` are in bash.
  (`ENV`, the variable of `sh`, is only read by interactive shells.)
- **It relies on behaviours that the specification does not promise**: that the CLI passes the options that a feature does not declare, and the wrapper script it generates. A future version of
  the CLI could change them; the symptom is that the `[override-dependencies-options]` lines are no longer in the log.
- **`BASH_ENV` stays defined in the container.** Every non-interactive bash reads the hook, which does nothing (and prints nothing) outside the installation of a feature.
- The editor does not complete these options, as they are not declared.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/override-dependencies-options/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
