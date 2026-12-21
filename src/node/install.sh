#!/bin/sh
# Installs Node.js through mise (checksum verified against mise.lock) and links node, npm and npx into PATH.
# VERSION selects the major line (22, 24 or 26). All three are locked, so each install is verified.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
VERSION=${VERSION:-26}
case "$VERSION" in 22|24|26) ;; *) echo "node: version must be 22, 24 or 26" >&2; exit 1 ;; esac
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install "node@$VERSION"
home=$(mise where "node@$VERSION")
test -x "$home/bin/node"
mkdir -p "$prefix/bin"
for b in node npm npx; do ln -sf "$home/bin/$b" "$prefix/bin/$b"; done
