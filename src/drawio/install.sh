#!/bin/sh
# Downloads the draw.io .deb through mise (checksum verified against mise.lock), then installs it with apt.
# mise stores the .deb under the name "drawio", so it is copied to a .deb path for apt.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 0755 "$tmp"
export MISE_DATA_DIR="$tmp/mise" MISE_CACHE_DIR="$tmp/cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
cp "$(mise where github:jgraph/drawio-desktop)/drawio" "$tmp/drawio.deb"
head -c 8 "$tmp/drawio.deb" | grep -q '^!<arch>' || { echo "drawio: downloaded file is not a .deb archive" >&2; exit 1; }
if [ -z "${SKIP_APT:-}" ]; then
  apt-get update
  apt-get install -y --no-install-recommends "$tmp/drawio.deb" xvfb xauth
  rm -rf /var/lib/apt/lists/*
fi
mkdir -p "$prefix/bin"
install -m 0755 "$here/drawio" "$prefix/bin/drawio"
