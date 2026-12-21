#!/bin/sh
# Installs Deno through mise (checksum verified against mise.lock).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
home=$(mise where deno)
test -x "$home/bin/deno"
mkdir -p "$prefix/bin"
ln -sf "$home/bin/deno" "$prefix/bin/deno"
