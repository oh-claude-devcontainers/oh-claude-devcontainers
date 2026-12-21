#!/bin/sh
# Installs Python (VERSION selects the release line) and uv through mise, from mise.toml and mise.lock.
# Every download is checked against the lockfile. Links python, python3, pip3, uv and uvx into PATH.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
VERSION=${VERSION:-3.14}
case "$VERSION" in 3.11|3.12|3.13|3.14|3.15) ;; *) echo "python: version must be 3.11, 3.12, 3.13, 3.14 or 3.15" >&2; exit 1 ;; esac
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install "python@$VERSION" uv
py=$(mise where "python@$VERSION")
test -x "$py/bin/python3"
mkdir -p "$prefix/bin"
for b in python python3 pip3; do
  if [ -e "$py/bin/$b" ]; then ln -sf "$py/bin/$b" "$prefix/bin/$b"; fi
done
uv=$(mise which uv)
ln -sf "$uv" "$prefix/bin/uv"
uvx=$(dirname "$uv")/uvx
if [ -x "$uvx" ]; then ln -sf "$uvx" "$prefix/bin/uvx"; fi
