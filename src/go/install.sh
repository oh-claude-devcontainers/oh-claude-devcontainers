#!/bin/sh
# Installs Go and dlv through mise (both checksum-verified against mise.lock), and builds gopls at a pinned module version.
# gopls has no release binaries, so the go: backend builds it; mise.lock pins its version only, and Go's checksum
# database is the integrity check for that build.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
VERSION=${VERSION:-1.27}
case "$VERSION" in 1.27) ;; *) echo "go: only 1.27 is supported (gopls v0.24.0 needs Go 1.27+)" >&2; exit 1 ;; esac
if ! command -v gcc >/dev/null 2>&1 && [ -z "${SKIP_APT:-}" ]; then
  apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*
fi
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
goroot=$(mise where go)
rm -rf "$prefix/go"
ln -s "$goroot" "$prefix/go"
mkdir -p "$prefix/bin"
ln -sf "$prefix/go/bin/go" "$prefix/bin/go"
ln -sf "$prefix/go/bin/gofmt" "$prefix/bin/gofmt"
ln -sf "$(mise which gopls)" "$prefix/bin/gopls"
ln -sf "$(mise which dlv)" "$prefix/bin/dlv"
