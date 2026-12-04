# Image of the Gortex daemon, built on the host's Docker by start.sh (the version is a build argument).
FROM alpine:3
ARG GORTEX_VERSION=latest
RUN apk add --no-cache git ca-certificates curl \
    && case "$(uname -m)" in x86_64) arch=amd64 ;; aarch64) arch=arm64 ;; *) echo "unsupported architecture" >&2; exit 1 ;; esac \
    && if [ "$GORTEX_VERSION" = latest ]; then base=https://github.com/zzet/gortex/releases/latest/download; \
       else base="https://github.com/zzet/gortex/releases/download/$GORTEX_VERSION"; fi \
    && curl -fsSL "$base/gortex_linux_${arch}.tar.gz" | tar -xz -C /usr/local/bin gortex \
    && apk del curl \
    && mkdir -p /gortex-home/.gortex && chmod -R 777 /gortex-home
# The daemon runs as the uid of the devcontainer user (--user), so HOME is writable by anyone.
ENV HOME=/gortex-home \
    GIT_CONFIG_COUNT=1 \
    GIT_CONFIG_KEY_0=safe.directory \
    GIT_CONFIG_VALUE_0=*
