#!/bin/sh
# Installs kubectl through mise (checksum verified against mise.lock). VERSION picks the minor line to match your cluster.
# Links the binary from the install directory: `mise which` resolves a bare tool name, not a line, for multi-line configs.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
VERSION=${VERSION:-1.38}
case "$VERSION" in 1.35|1.36|1.37|1.38) ;; *) echo "kubectl: version must be 1.35, 1.36, 1.37 or 1.38" >&2; exit 1 ;; esac
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install "kubectl@$VERSION"
home=$(mise where "kubectl@$VERSION")
test -x "$home/kubectl"
mkdir -p "$prefix/bin"
ln -sf "$home/kubectl" "$prefix/bin/kubectl"
