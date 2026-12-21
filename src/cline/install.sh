#!/bin/sh
# Installs the Cline CLI through mise (npm package, version locked in mise.lock). For Zed (EDITORS=zed or both),
# registers it as a custom ACP agent. Creates the Cline state directory the named volume is mounted on.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
user=${_REMOTE_USER:-developer}
home=${_REMOTE_USER_HOME:-/home/$user}
editors=${EDITORS:-both}
cache=$(mktemp -d)
trap 'rm -rf "$cache"' EXIT
export MISE_DATA_DIR="$prefix/share/mise" MISE_CACHE_DIR="$cache" MISE_TRUSTED_CONFIG_PATHS="$here" MISE_LOCKED=1 MISE_YES=1
cd "$here"
mise install
mkdir -p "$prefix/bin"
ln -sf "$(mise which cline)" "$prefix/bin/cline"
ln -sf "$(mise which node)" "$prefix/bin/node"
mkdir -p "$home/.cline"
if [ "$(id -u)" = 0 ]; then chown "$user" "$home/.cline"; fi
case "$editors" in
  zed|both)
    mkdir -p "$home/.config/zed"
    install -m 0644 "$here/zed-server-settings.json" "$home/.config/zed/settings.json"
    if [ "$(id -u)" = 0 ]; then chown -R "$user" "$home/.config"; fi ;;
  vscode) ;;
  *) echo "cline: editors must be zed, vscode or both" >&2; exit 1 ;;
esac
