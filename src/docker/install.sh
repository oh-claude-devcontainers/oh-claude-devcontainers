#!/bin/sh
# Installs the Docker CLI (static release, sha256 checked against the published value), buildx and compose
# (both checksum-verified through mise.lock). Installs no daemon.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
DOCKER_VERSION=29.10.2
case "$(uname -m)" in
  x86_64)  arch=x86_64;  sha=6813af07af22b513006ef8c5a06ce9de8e19342274fdd300999ebd11ef5501d9 ;;
  aarch64) arch=aarch64; sha=99b00c61e432feedd1c723fb95c9d8b639e7d46948d527346764f467611d205f ;;
  *) echo "docker: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/docker.tgz" "https://download.docker.com/linux/static/stable/${arch}/docker-${DOCKER_VERSION}.tgz"
echo "$sha  $tmp/docker.tgz" | sha256sum -c -
tar -xzf "$tmp/docker.tgz" -C "$tmp"
mkdir -p "$prefix/bin" "$prefix/libexec/docker/cli-plugins"
install -m 0755 "$tmp/docker/docker" "$prefix/bin/docker"
cache=$(mktemp -d)
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
buildx=$(find "$(mise where github:docker/buildx)" -maxdepth 1 -name "buildx-*" | head -1)
test -x "$buildx"
install -m 0755 "$buildx" "$prefix/libexec/docker/cli-plugins/docker-buildx"
compose=$(mise where github:docker/compose)
compose_bin="$compose/docker-compose"
test -x "$compose_bin"
install -m 0755 "$compose_bin" "$prefix/libexec/docker/cli-plugins/docker-compose"
rm -rf "$cache"
