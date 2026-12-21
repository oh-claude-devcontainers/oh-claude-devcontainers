#!/bin/sh
# Regenerates every src/*/mise.lock (sha256 per tool and platform) for linux-x64 and linux-arm64.
# Needs mise on PATH. Run after editing any src/*/mise.toml, then commit the lockfiles.
# Add --check to fail instead of writing when a lockfile is behind its mise.toml.
# Installs each Feature's tools first: mise locks Python-graph packages (pypi:) only when their interpreter is present.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
check=
[ "${1:-}" = --check ] && check=--check
for f in "$root"/src/*/mise.toml; do
  d=$(dirname "$f")
  echo "== $(basename "$d")"
  (
    cd "$d"
    export MISE_TRUSTED_CONFIG_PATHS="$d"
    if [ -z "$check" ]; then mise install >/dev/null; fi
    mise lock --platform linux-x64,linux-arm64 $check
  )
done
