#!/bin/sh
# Installs Bun through mise (checksum verified against mise.lock).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
home=$(mise where bun)
test -x "$home/bin/bun"
mkdir -p "$prefix/bin"
for b in bun bunx; do
  if [ -e "$home/bin/$b" ]; then ln -sf "$home/bin/$b" "$prefix/bin/$b"; fi
done
