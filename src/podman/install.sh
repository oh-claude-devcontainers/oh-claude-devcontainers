#!/bin/sh
# Installs rootless Podman from the Debian packages (checked by apt's signatures), sets up the configuration for running
# it inside a container, and gives the remote user a subuid/subgid range. Needs root. Run this Feature only on purpose:
# at runtime it needs /dev/fuse, a user namespace, seccomp=unconfined and label=disable, which the devcontainer metadata requests.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
user=${_REMOTE_USER:-developer}
home=${_REMOTE_USER_HOME:-/home/$user}
if [ -z "${SKIP_APT:-}" ]; then
  apt-get update
  apt-get install -y --no-install-recommends \
    podman crun conmon netavark aardvark-dns passt slirp4netns uidmap fuse-overlayfs catatonit containers-common
  rm -rf /var/lib/apt/lists/*
fi
conf=${CONF_DIR:-/etc/containers}
mkdir -p "$conf"
install -m 0644 "$here/containers.conf" "$conf/containers.conf"
install -m 0644 "$here/storage.conf" "$conf/storage.conf"
# A 65536-id range: a small range runs out for multi-user images.
subid=${SUBID_DIR:-/etc}
for f in subuid subgid; do
  touch "$subid/$f"
  if ! grep -q "^$user:" "$subid/$f"; then echo "$user:100000:65536" >> "$subid/$f"; fi
done
mkdir -p "$home/.local/share/containers"
if [ "$(id -u)" = 0 ]; then chown -R "$user" "$home/.local"; fi
