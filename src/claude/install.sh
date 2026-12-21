#!/bin/sh
# Installs claude-agent-acp through mise (checksum verified against mise.lock). For Zed (EDITORS=zed or both),
# registers it in Zed's in-container server settings. VS Code's extension is installed by the editor from devcontainer.json.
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
dir=$(mise where github:agentclientprotocol/claude-agent-acp)
test -x "$dir/claude-agent-acp"
mkdir -p "$prefix/lib"
rm -rf "$prefix/lib/claude-agent-acp"
ln -s "$dir" "$prefix/lib/claude-agent-acp"
case "$editors" in
  zed|both)
    mkdir -p "$home/.config/zed"
    install -m 0644 "$here/zed-server-settings.json" "$home/.config/zed/settings.json"
    if [ "$(id -u)" = 0 ]; then chown -R "$user" "$home/.config"; fi ;;
  vscode) ;;
  *) echo "claude: editors must be zed, vscode or both" >&2; exit 1 ;;
esac
