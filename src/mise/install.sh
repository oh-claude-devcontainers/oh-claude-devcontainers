#!/bin/sh
# Installs the mise binary. This is the one hand-pinned download: mise cannot lock itself.
# Every other Feature installs through mise from its own mise.lock.
set -eu
VERSION=v2026.12.14
case "$(uname -m)" in
  x86_64) arch=x64; sha=84f22ab67d913ff12e98d6275c0a5aa4d11bcfa6cd2e55deda364982575c336a ;;
  aarch64) arch=arm64; sha=ccb47c46a9e728ab2fb7943219d8ea42ab290084febd5fe090253d1a6484aba7 ;;
  *) echo "mise: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac
prefix=${PREFIX:-/usr/local}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/mise" "https://github.com/jdx/mise/releases/download/${VERSION}/mise-${VERSION}-linux-${arch}"
echo "$sha  $tmp/mise" | sha256sum -c -
mkdir -p "$prefix/bin"
install -m 0755 "$tmp/mise" "$prefix/bin/mise"
