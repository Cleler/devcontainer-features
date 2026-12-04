
# Claude Gortex (claude-gortex)

Gortex (code knowledge graph, MCP server) for Claude Code (CLI and VS Code extension): the daemon runs in its own container on the host's Docker, the project is wired to Claude Code automatically

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/claude-gortex:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Gortex release to run in the daemon container ('latest' or a tag such as v0.64.12). | string | latest |
| autoInit | Run 'gortex init' in the project when its .mcp.json does not declare gortex yet (writes .mcp.json, .claude/settings*.json, skills, AGENTS.md and CLAUDE.md). | boolean | true |
| agents | Agents configured by 'gortex init' (comma-separated, as the --agents flag of Gortex). | string | claude-code |
| hookMode | Posture of the Claude Code hooks: 'deny' redirects Grep/Glob/Read of indexed source to Gortex, 'enrich' never denies and appends graph context after the tool. | string | deny |

# Gortex for Claude Code

[Gortex](https://github.com/zzet/gortex) indexes the code of a project into a knowledge graph and serves it to Claude
Code as an MCP server (plus hooks that steer the agent towards it). This feature runs the Gortex **daemon in its own
container on the host's Docker** (like a CloudBeaver next to a project) and wires the project to Claude Code, for the
CLI and for the VS Code extension alike. Nothing of Gortex is installed in the devcontainer except a small `gortex`
command that forwards to the daemon container.

## Requirements

> [!WARNING]
> The feature depends on [`docker-outside-of-docker`](../docker-outside-of-docker) (the host's Docker socket) and on
> [`claude`](../claude) (which expects a **non-root user named `vscode`, with `sudo`**, and has its own host prerequisite:
> see its README).

- The workspace of the devcontainer must be a **bind mount or a volume** (the default of Dev Containers); the daemon
  container mounts the same one. The workspace is not available in a devcontainer that copies it into the image.
- The Docker host must reach `github.com` the first time (the image of the daemon downloads the release of Gortex), and
  the daemon downloads its embedding model (about 90 MB) at the first run.

## How it works

At each start of the devcontainer (`postStartCommand`, from the workspace folder), `start.sh`:

1. finds the **host path** of the workspace, from the mounts of the devcontainer itself (`docker inspect`);
2. builds, once, the image `claude-gortex:<version>` on the host (Alpine + the Gortex release, a Dockerfile of the
   feature, nothing to install on the host);
3. starts the container `gortex-<hash of the host path>` (restart policy `unless-stopped`), **one per project**, running
   `gortex daemon start` as the uid/gid of the devcontainer user, with the workspace mounted **at the same path** as in
   the devcontainer and an index kept in the volume `gortex-<hash>-data` (it survives rebuilds of the devcontainer);
4. tracks the workspace in the daemon (`gortex track`);
5. if `.mcp.json` does not declare gortex yet (`autoInit`), runs `gortex init --yes --agents=claude-code`: it writes
   `.mcp.json`, `.claude/settings.json`, `.claude/settings.local.json` (hooks), the generated skills, `AGENTS.md` and
   `CLAUDE.md`. It never touches a project that already declares gortex;
6. approves the server in `.claude/settings.local.json` (`enabledMcpjsonServers`), so Claude Code does not ask.

Everything Gortex generates calls `gortex` (`gortex mcp` in `.mcp.json`, `/usr/local/bin/gortex hook` in the hooks): the
`gortex` command of the devcontainer is a shim running `docker exec -i -w <folder> <container> gortex …` (stdin and
the terminal are forwarded). So the MCP server and the hooks work unchanged for the CLI and for the extension, and the
other `gortex` commands (`gortex status`, `gortex query`…) work in the terminal. The files written in the project are
yours: commit them, or add them to `.gitignore`.

The daemon container is **not removed** with the devcontainer (it is on the host, and its index is worth keeping).
Remove it by hand: `docker rm -f gortex-<hash>` (find it with `docker ps -a --filter label=claude-gortex=1`), then
`docker volume rm gortex-<hash>-data`. To change the version, change the option and rebuild: a new image and a new
container are made with the next start (remove the old container first, as above, to free it).

## Limits

- Gortex watches the files of the workspace through the bind mount: on Docker Desktop (Windows/macOS), file events may
  be late.
- The hook (`deny` by default, the Gortex default) redirects the `Grep`, `Glob` and `Read` of Claude Code on indexed
  source to Gortex; use `hookMode: enrich` for a milder posture.
- The version `latest` is resolved when the image is built: it is not refreshed afterwards (pin a version to control it).
- GitHub Codespaces has no access to a host Docker: the feature does nothing useful there.

## Supported distributions

The ones of `docker-outside-of-docker` and `claude`: Debian, Ubuntu, Alpine, Fedora/Rocky (Dev Containers base images
recommended). The daemon container is Alpine, on `amd64` or `arm64`.

## Changelog

| Version | Notes |
| ------- | ----- |
| 1.0.0 | Initial version |


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/claude-gortex/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
