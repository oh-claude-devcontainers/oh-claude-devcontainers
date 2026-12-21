#!/bin/sh
# Installs Lua (VERSION selects the line), LuaRocks (from the upstream v3.13.0 tag, sha256-checked), lua-language-server and StyLua.
# The luarocks.org release tarball ships a rockspec with two tag lines, which does not parse; the GitHub tag archive does.
# Lua builds from source through mise, so gcc and make must be present. LuaRocks needs unzip at configure time.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
VERSION=${VERSION:-5.4}
case "$VERSION" in 5.1|5.3|5.4|5.5) ;; *) echo "lua: version must be 5.1, 5.3, 5.4 or 5.5" >&2; exit 1 ;; esac
LUAROCKS_VERSION=3.13.0
LUAROCKS_SHA256=71adfead6966e2912034b8fb8103dd343c3adc6c91a276f1d209eebbaefe3a15
if ! command -v gcc >/dev/null 2>&1 || ! command -v make >/dev/null 2>&1 || ! command -v unzip >/dev/null 2>&1; then
  if [ -z "${SKIP_APT:-}" ]; then
    apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev make unzip && rm -rf /var/lib/apt/lists/*
  fi
fi
cache=$(mktemp -d)
tmp=$(mktemp -d)
trap 'rm -rf "$cache" "$tmp"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install "lua@$VERSION" lua-language-server stylua
mkdir -p "$prefix/bin"
ln -sf "$(mise where "lua@$VERSION")/bin/lua" "$prefix/bin/lua"
ln -sf "$(mise where "lua@$VERSION")/bin/luac" "$prefix/bin/luac"
ln -sf "$(mise which lua-language-server)" "$prefix/bin/lua-language-server"
ln -sf "$(mise which stylua)" "$prefix/bin/stylua"
curl -fsSL -o "$tmp/luarocks.tar.gz" "https://github.com/luarocks/luarocks/archive/refs/tags/v${LUAROCKS_VERSION}.tar.gz"
echo "$LUAROCKS_SHA256  $tmp/luarocks.tar.gz" | sha256sum -c -
tar -xzf "$tmp/luarocks.tar.gz" -C "$tmp"
( cd "$tmp/luarocks-${LUAROCKS_VERSION}" && ./configure --prefix="$prefix/luarocks" --with-lua="$(mise where "lua@$VERSION")" >/dev/null && make bootstrap >/dev/null )
ln -sf "$prefix/luarocks/bin/luarocks" "$prefix/bin/luarocks"
