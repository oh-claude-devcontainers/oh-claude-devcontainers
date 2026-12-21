#!/bin/sh
# Merge fragment patches into a devcontainer.json with jq (>= 1.7).
# usage: sh merge-devcontainer.sh [--editor zed|vscode]... TARGET PATCH [PATCH ...]
# Patches merge in order and must not disagree; the TARGET file wins on scalars and is rewritten in place.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
editors=
while [ "${1:-}" = --editor ]; do
  [ $# -ge 2 ] || { echo "--editor needs a value" >&2; exit 2; }
  editors="$editors $2"
  shift 2
done
[ $# -ge 2 ] || { echo "usage: $0 [--editor E]... TARGET PATCH..." >&2; exit 2; }
target=$1
shift
# Build the JSON array from the collected names; empty list keeps all editors.
list=$(jq -cn --arg e "$editors" '$e | split(" ") | map(select(length > 0))')
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
# jq reads patches first and the target last, so the target wins; write to a temp file so a failed merge leaves TARGET untouched.
jq -s -f "$here/merge-devcontainer.jq" --argjson editors "$list" "$@" "$target" > "$tmp"
mv "$tmp" "$target"
