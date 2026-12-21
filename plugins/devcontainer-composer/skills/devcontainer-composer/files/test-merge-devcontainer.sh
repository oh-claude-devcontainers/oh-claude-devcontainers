#!/bin/sh
# Self-check for merge-devcontainer.sh. Run: sh test-merge-devcontainer.sh (needs jq >= 1.7).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
m="$here/merge-devcontainer.sh"
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
w() { printf '%s\n' "$2" > "$d/$1"; }
w a.json '{"customizations":{"zed":{"extensions":["x"]},"vscode":{"extensions":["y"]}}}'
w b.json '{"customizations":{"vscode":{"extensions":["y","z"]}}}'
w t.json '{"name":"p"}'
sh "$m" "$d/t.json" "$d/a.json" "$d/b.json"
jq -e '.name=="p" and (.customizations.zed.extensions==["x"]) and (.customizations.vscode.extensions==["y","z"])' "$d/t.json" >/dev/null
w t2.json '{"name":"p"}'; sh "$m" --editor zed "$d/t2.json" "$d/a.json" "$d/b.json"
jq -e '.customizations|keys==["zed"]' "$d/t2.json" >/dev/null
w c.json '{"customizations":{"vscode":{"settings":{"k":"off"}}}}'
w e.json '{"customizations":{"vscode":{"settings":{"k":"local"}}}}'
w t3.json '{}'
if sh "$m" "$d/t3.json" "$d/c.json" "$d/e.json" 2>/dev/null; then echo "FAIL: conflict not detected"; exit 1; fi
jq -e '.==  {}' "$d/t3.json" >/dev/null && echo "conflict leaves target untouched"
w t4.json '{"customizations":{"vscode":{"settings":{"k":"proxy"}}}}'
sh "$m" "$d/t4.json" "$d/c.json"
jq -e '.customizations.vscode.settings.k=="proxy"' "$d/t4.json" >/dev/null
w t5.json '{"name":"p"}'; sh "$m" "$d/t5.json" "$d/a.json" "$d/b.json"; first=$(cat "$d/t5.json")
sh "$m" "$d/t5.json" "$d/a.json" "$d/b.json"; [ "$first" = "$(cat "$d/t5.json")" ]
echo "merge-devcontainer self-check ok"
