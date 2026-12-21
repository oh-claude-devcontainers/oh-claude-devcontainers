#!/bin/sh
# Installs pnpm through mise (checksum verified against mise.lock). VERSION picks the major line. No node needed to run it.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
VERSION=${VERSION:-12}
case "$VERSION" in 10|11|12) ;; *) echo "pnpm: version must be 10, 11 or 12" >&2; exit 1 ;; esac
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install "pnpm@$VERSION"
home=$(mise where "pnpm@$VERSION")
mkdir -p "$prefix/bin"
for b in pnpm pnpx; do
  if [ -x "$home/$b" ]; then ln -sf "$home/$b" "$prefix/bin/$b"; fi
done
test -x "$prefix/bin/pnpm"
