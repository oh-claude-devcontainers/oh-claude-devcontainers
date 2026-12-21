#!/bin/sh
# Installs the Helm and Kubernetes manifest checkers through mise (checksum verified against mise.lock).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
mkdir -p "$prefix/bin"
for t in kubeconform kube-linter helm-docs; do
  ln -sf "$(mise where "$t")/$t" "$prefix/bin/$t"
done
