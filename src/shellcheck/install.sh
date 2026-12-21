#!/bin/sh
# Installs shellcheck through mise from mise.toml and mise.lock (mise verifies each download's sha256).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
mkdir -p "$prefix/bin"
ln -sf "$(mise which shellcheck)" "$prefix/bin/shellcheck"
