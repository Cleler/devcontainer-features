<h1 align="center">Dev Container Features</h1>

<p align="center">
  <strong>A registry of Dev Container Features.</strong>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Cleler/devcontainer-features?color=blue" alt="license" /></a>
  <a href="https://github.com/Cleler/devcontainer-features"><img src="https://img.shields.io/github/last-commit/Cleler/devcontainer-features" alt="last commit" /></a>
  <a href="https://containers.dev/features"><img src="https://img.shields.io/badge/devcontainer-features-blue?logo=visual-studio-code&logoColor=white" alt="DevContainer Features" /></a>
</p>

---

## Overview

This repository is a registry of [Dev Container Features](https://containers.dev/implementors/features/), published to the GitHub Container Registry. Each feature can be referenced directly in any `devcontainer.json`:

```
ghcr.io/Cleler/devcontainer-features/<feature-name>
```

The features are independent of each other. When one needs another, it declares it with `dependsOn` and the other one is installed automatically: see the [Dependency Graph](#dependency-graph).

## Features

### alpine-fix-dev-containers-oss-extension

Makes the VSCodium server installed by the dev-containers-oss extension work in an Alpine container, by replacing its glibc build with the musl one (does nothing on other distributions).

[📖 Documentation](./src/alpine-fix-dev-containers-oss-extension/README.md)

### claude

Claude Code (CLI and VS Code extension) with a configuration shared between all devcontainers and independent from the host's own installation.

[📖 Documentation](./src/claude/README.md)

### claude-code

The Claude Code CLI, installed globally.

[📖 Documentation](./src/claude-code/README.md)

### claude-plugin-devcontainer

A Claude Code plugin (`devcontainer`) with the skills and agents for working in a devcontainer.

[📖 Documentation](./src/claude-plugin-devcontainer/README.md)

### common

A base for a development container: the user `vscode` with `sudo`, git, Oh My Bash! and a shell history kept across rebuilds.

[📖 Documentation](./src/common/README.md)

### docker-outside-of-docker

The Docker CLI, using the host's Docker socket.

[📖 Documentation](./src/docker-outside-of-docker/README.md)

### github-cli

The GitHub CLI (`gh`), with its extensions.

[📖 Documentation](./src/github-cli/README.md)

### github-dev

The GitHub CLI (via `github-cli`) and the GitHub extensions of the editor (Pull Requests & Issues, GitHub Actions), with `gh` authenticated from `GH_TOKEN` / `GITHUB_TOKEN`.

[📖 Documentation](./src/github-dev/README.md)

### node

Node.js (via nvm), yarn and pnpm.

[📖 Documentation](./src/node/README.md)

### shell-history

The history of bash and zsh, kept across rebuilds, with one history per project.

[📖 Documentation](./src/shell-history/README.md)

## Usage

Reference the features you want in your `devcontainer.json`:

```json
{
    "features": {
        "ghcr.io/Cleler/devcontainer-features/node:1": {},
        "ghcr.io/Cleler/devcontainer-features/claude:1": {}
    }
}
```

Each feature documents its options and its requirements in its own README.

## Available Features

| Feature | Description | Depends on | Documentation |
|---------|-------------|------------|---------------|
| [alpine-fix-dev-containers-oss-extension](./src/alpine-fix-dev-containers-oss-extension) | Makes the dev-containers-oss extension's VSCodium server work on Alpine (musl build instead of glibc) | — | [README](./src/alpine-fix-dev-containers-oss-extension/README.md) |
| [claude](./src/claude) | Claude Code CLI + VS Code extension, configuration shared between all devcontainers | `claude-code` | [README](./src/claude/README.md) |
| [claude-code](./src/claude-code) | Claude Code CLI | `node` | [README](./src/claude-code/README.md) |
| [claude-plugin-devcontainer](./src/claude-plugin-devcontainer) | Claude Code plugin with skills and agents for working in a devcontainer | `claude` | [README](./src/claude-plugin-devcontainer/README.md) |
| [common](./src/common) | Base of a development container: user `vscode` with sudo, git, Oh My Bash!, shell history | `shell-history`, `common-utils` (official), `git` (official) | [README](./src/common/README.md) |
| [docker-outside-of-docker](./src/docker-outside-of-docker) | Docker CLI (Buildx, Compose) using the host's Docker socket | — | [README](./src/docker-outside-of-docker/README.md) |
| [github-cli](./src/github-cli) | GitHub CLI (`gh`) and its extensions | — | [README](./src/github-cli/README.md) |
| [github-dev](./src/github-dev) | GitHub CLI and GitHub extensions of the editor, `gh` authenticated from a token | `github-cli` | [README](./src/github-dev/README.md) |
| [node](./src/node) | Node.js via nvm, yarn, pnpm | — | [README](./src/node/README.md) |
| [shell-history](./src/shell-history) | Shell history (bash, zsh) kept across rebuilds, one per project | — | [README](./src/shell-history/README.md) |

## Dependency Graph

A solid arrow means "depends on": the feature at the end of the arrow is installed along with the other one. A thick arrow means "installs after" (`installsAfter`: only an order, nothing is installed). A dashed arrow means "adapted from": the feature is a copy of the official one, kept up to date with it (see "Official versions" in [AGENTS.md](./AGENTS.md)).

The same graph, with colours, is drawn in [utils/internal-dependencies/graph](./utils/internal-dependencies/graph) (Excalidraw drawing and its SVG): update the drawing with this one.

```mermaid
flowchart BT
    subgraph official["Official versions"]
        subgraph anthropics["anthropics"]
            official-claude-code["claude-code"]
        end
        subgraph devcontainers["devcontainers"]
            official-node["node"]
            official-docker["docker-outside-of-docker"]
            official-common-utils["common-utils"]
            official-git["git"]
            official-github-cli["github-cli"]
        end
        subgraph helpers4["helpers4"]
            official-github-dev["github-dev"]
        end
    end

    node["node"]
    docker["docker-outside-of-docker"]
    github-cli["github-cli"]
    github-dev["github-dev"] --> github-cli
    shell-history["shell-history"]
    common["common"] --> shell-history
    common --> official-common-utils
    common --> official-git
    alpine-fix["alpine-fix-dev-containers-oss-extension"]
    claude-code["claude-code"] --> node
    claude["claude"] --> claude-code
    claude-plugin-devcontainer["claude-plugin-devcontainer"] --> claude

    node ==> official-common-utils
    docker ==> official-common-utils
    shell-history ==> official-common-utils
    github-cli ==> official-common-utils
    github-cli ==> official-git
    github-dev ==> official-common-utils
    github-dev ==> official-git

    node -.-> official-node
    docker -.-> official-docker
    github-cli -.-> official-github-cli
    github-dev -.-> official-github-dev
    claude-code -.-> official-claude-code
```

## Development

This repository follows the [Dev Container Features specification](https://containers.dev/implementors/features/). The rules of the repository (structure, tests, versions, CI) are in [AGENTS.md](./AGENTS.md).

### Testing

Features can be tested locally using the [Dev Container CLI](https://github.com/devcontainers/cli):

```bash
# Test a feature (autogenerated tests and scenarios)
devcontainer features test -f node .

# Test the scenarios that combine several features
devcontainer features test --global-scenarios-only .
```

### Publishing

Publishing is automatic. After each push on `main`, the [Automated Maintenance](.github/workflows/automated-maintenance.yaml) workflow:

- increments the patch version of each feature whose code changed since its last release (`README.md` and `NOTES.md` changes don't count; for a bigger change, increment the version yourself in `devcontainer-feature.json`),
- regenerates the READMEs that are not what `NOTES.md` and `devcontainer-feature.json` generate,
- puts both in one pull request (`automated-maintenance-<date>`), merged automatically once its checks pass, whose `release / check` publishes the new versions to GHCR with one annotated tag per feature (`feature_<id>_<version>`),
- publishes directly a feature whose version has no tag yet (a new feature, a version you incremented yourself).

It needs a GitHub App (secrets `APP_ID` and `APP_PRIVATE_KEY`, with the *Contents* and *Pull requests* write permissions, installed on this repository) and *Allow auto-merge* in the repository settings. By default, GHCR packages are `private`: mark each one as `public` in its package settings.

## Contributing

Contributions are welcome! Please follow the established feature structure ([AGENTS.md](./AGENTS.md)) and test your changes before submitting.

1. Fork the repository
2. Create a feature branch
3. Add your feature or fix following the established patterns
4. Test it
5. Submit a pull request

## License

This project is licensed under the MIT License, see the [LICENSE](LICENSE) file for details.

## Acknowledgments

Inspired by the official [Dev Containers Features](https://github.com/devcontainers/features) repository.
