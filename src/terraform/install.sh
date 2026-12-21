#!/bin/sh
# Installs Terraform and its linters through mise (checksum verified against mise.lock) and links each binary into PATH.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
mkdir -p "$prefix/bin"
for t in terraform tflint terraform-docs trivy; do
  ln -sf "$(mise where "$t")/$t" "$prefix/bin/$t"
done
