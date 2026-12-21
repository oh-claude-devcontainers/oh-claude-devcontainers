#!/bin/sh
# Installs the PlantUML jar through mise from mise.toml and mise.lock, plus a launcher and Graphviz.
# Needs a JDK on PATH (the java Feature).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
command -v java >/dev/null 2>&1 || { echo "plantuml: java not on PATH; add the java Feature" >&2; exit 1; }
if ! command -v dot >/dev/null 2>&1; then
  apt-get update && apt-get install -y --no-install-recommends graphviz fontconfig fonts-dejavu-core && rm -rf /var/lib/apt/lists/*
fi
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
mkdir -p "$prefix/lib/plantuml" "$prefix/bin"
install -m 0644 "$(mise where github:plantuml/plantuml)/plantuml-1.2026.10.jar" "$prefix/lib/plantuml/plantuml.jar"
install -m 0755 "$here/plantuml" "$prefix/bin/plantuml"
