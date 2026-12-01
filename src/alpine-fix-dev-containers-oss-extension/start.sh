#!/bin/sh
#
# postStartCommand: starts, in the background, the watcher that fixes the server of the extension (fix-server.sh).
# Does nothing outside Alpine, or if the watcher already runs.

[ -f /etc/alpine-release ] || exit 0

PID_FILE="${HOME}/.alpine-fix-dev-containers-oss-extension.pid"
if [ -f "${PID_FILE}" ] && kill -0 "$(cat "${PID_FILE}")" 2> /dev/null; then
    exit 0
fi

# Detached from the lifecycle command (own session, no inherited descriptor), or the CLI would wait for it
setsid /usr/local/share/alpine-fix-dev-containers-oss-extension/fix-server.sh \
    < /dev/null >> "${HOME}/.alpine-fix-dev-containers-oss-extension.log" 2>&1 &
exit 0
