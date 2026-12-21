#!/bin/sh
# Installs one JDK through mise from mise.toml and mise.lock. DISTRO and VERSION come from the Feature options.
# mise verifies the tarball's sha256 against the lockfile. JAVA_HOME is $PREFIX/java, a link to the install.
set -eu
DISTRO=${DISTRO:-temurin}
VERSION=${VERSION:-25}
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
spec="java@${DISTRO}-${VERSION}"
mise install "$spec"
home=$(mise where "$spec")
test -x "$home/bin/javac"
rm -rf "$prefix/java"
ln -s "$home" "$prefix/java"
mkdir -p "$prefix/bin"
for b in java javac jar jshell; do
  if [ -x "$home/bin/$b" ]; then ln -sf "$prefix/java/bin/$b" "$prefix/bin/$b"; fi
done
