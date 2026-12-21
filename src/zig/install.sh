#!/bin/sh
# Installs Zig through mise (checksum verified against mise.lock). The Zig archive keeps its binary and lib/ together.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
home=$(mise where zig)
test -x "$home/zig"
rm -rf "$prefix/zig"
ln -s "$home" "$prefix/zig"
mkdir -p "$prefix/bin"
ln -sf "$prefix/zig/zig" "$prefix/bin/zig"
