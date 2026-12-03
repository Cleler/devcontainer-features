
# Alpine fix for the s-h-a-d-o-w.dev-containers-oss extension (alpine-fix-dev-containers-oss-extension)

Makes the VSCodium server installed by the s-h-a-d-o-w.dev-containers-oss extension work in an Alpine container, by replacing its glibc build with the musl one. Does nothing on other distributions

## Example Usage

```json
"features": {
    "ghcr.io/Cleler/devcontainer-features/alpine-fix-dev-containers-oss-extension:1": {}
}
```



## Requirements

Nothing to add. It is meant for a devcontainer opened in VSCodium with the
[dev-containers-oss](https://github.com/s-h-a-d-o-w/dev-containers-oss) extension, on an Alpine image. In any other case it
does nothing, so it is harmless to keep it in a `devcontainer.json` shared with other setups.

## The problem

The extension installs the VSCodium server in the container (`~/.vscodium-server/bin/<commit>`). It asks for the `linux`
build, whatever the container (the operating system is hard-coded, only the architecture is detected). On Alpine that build
cannot start: its `node` is linked against glibc, which Alpine (musl) doesn't have, and the shell answers
`node: not found` (exit code 127). The extensions of the devcontainer then fail to install.

VSCodium publishes an `alpine` build of the server, with a musl `node`. This feature puts it where the extension put the
glibc one, until the extension itself does it (the fix is meant to be proposed to the extension).

## How it works

- The server is only downloaded when the editor attaches, long after the build: the feature can't fix it at build time.
  Its `postStartCommand` (`start.sh`) starts, as the remote user, a small background watcher (`fix-server.sh`, one at a time,
  log in `~/.alpine-fix-dev-containers-oss-extension.log`).
- The watcher looks every second in `~/.vscodium-server*/bin/*`. When a server's `node` is linked against glibc (the
  interpreter in its ELF header is `ld-linux`) and its download is over (its size no longer changes), it downloads the musl
  build of the same version (the `serverDownloadUrlTemplate` of the server's own `product.json`, with `${os}` set to `alpine`)
  and replaces the directory of the server with it.
- No compatibility layer (`gcompat`) is installed: the server runs with a real musl `node`. The feature installs `curl`, `tar`,
  `libstdc++` and `libgcc` (needed by that `node`).
- On another distribution, `start.sh` exits at once and nothing is installed but the two scripts.
- `fix-server.sh --once` fixes the servers present now and exits.

## Supported distributions

Alpine (the fix) and any other distribution (nothing happens).

## Limits

- Until the musl server is installed (a few seconds), `node` is a stub that waits for it, so the first start of the server is slow, not failed. If the download fails the stub gives up after 10 minutes.
- Only VSCodium servers (`~/.vscodium-server*`) are handled: VS Code has its own Dev Containers extension, which asks for the
  Alpine build itself.
- Needs access to `github.com` from the container, as the extension does.

## Changelog

| Version | Notes |
|---------|-------|
| 1.0.1 | A stub stands for `node` until the musl server is installed, so the first start of the server no longer fails |
| 1.0.0 | Initial version |

| 1.0.2 | Make alpine-fix work on a bare Alpine image, use alpine:latest for the devcontainer of the repository ([fe4e370](https://github.com/Cleler/devcontainer-features/commit/fe4e3701a9a4956288d1275dc661baa6c7991f63)) |

---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/Cleler/devcontainer-features/blob/main/src/alpine-fix-dev-containers-oss-extension/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
