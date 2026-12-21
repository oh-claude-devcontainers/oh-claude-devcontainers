#!/bin/sh
# Installs the Google Cloud SDK through mise (checksum verified against mise.lock) and links gcloud into PATH.
# The SDK keeps its bin/ next to its data, so the whole install directory is linked, not single files.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
home=$(mise where gcloud)
test -x "$home/bin/gcloud"
rm -rf "$prefix/google-cloud-sdk"
ln -s "$home" "$prefix/google-cloud-sdk"
mkdir -p "$prefix/bin"
for b in gcloud bq gsutil; do
  if [ -e "$home/bin/$b" ]; then ln -sf "$prefix/google-cloud-sdk/bin/$b" "$prefix/bin/$b"; fi
done
