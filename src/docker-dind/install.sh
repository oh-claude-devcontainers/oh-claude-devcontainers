#!/bin/sh
# Installs the daemon binaries from the same Docker release as the docker Feature, and an entrypoint that starts dockerd.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
DOCKER_VERSION=29.10.2
case "$(uname -m)" in
  x86_64)  arch=x86_64;  sha=6813af07af22b513006ef8c5a06ce9de8e19342274fdd300999ebd11ef5501d9 ;;
  aarch64) arch=aarch64; sha=99b00c61e432feedd1c723fb95c9d8b639e7d46948d527346764f467611d205f ;;
  *) echo "docker-dind: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/docker.tgz" "https://download.docker.com/linux/static/stable/${arch}/docker-${DOCKER_VERSION}.tgz"
echo "$sha  $tmp/docker.tgz" | sha256sum -c -
tar -xzf "$tmp/docker.tgz" -C "$tmp"
mkdir -p "$prefix/bin" "$prefix/share"
for b in dockerd containerd containerd-shim-runc-v2 runc ctr; do
  if [ -f "$tmp/docker/$b" ]; then install -m 0755 "$tmp/docker/$b" "$prefix/bin/$b"; fi
done
install -m 0755 "$here/docker-dind-init.sh" "$prefix/share/docker-dind-init.sh"
