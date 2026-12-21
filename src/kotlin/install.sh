#!/bin/sh
# Installs the Kotlin compiler through mise (checksum verified against mise.lock). kotlinc needs a JDK on PATH
# (the java Feature), so this installer refuses to continue without one.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
command -v java >/dev/null 2>&1 || { echo "kotlin: java not on PATH; add the java Feature" >&2; exit 1; }
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
home=$(mise where github:JetBrains/kotlin)
test -x "$home/bin/kotlinc"
rm -rf "$prefix/kotlin"
ln -s "$home" "$prefix/kotlin"
mkdir -p "$prefix/bin"
for b in kotlinc kotlin; do ln -sf "$prefix/kotlin/bin/$b" "$prefix/bin/$b"; done
