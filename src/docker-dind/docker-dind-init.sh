#!/bin/sh
# Entrypoint for the devcontainer: start dockerd in the background, then run the container command.
set -eu
if ! pgrep -x dockerd >/dev/null 2>&1; then
  dockerd --host=unix:///var/run/docker.sock >/var/log/dockerd.log 2>&1 &
fi
exec "$@"
