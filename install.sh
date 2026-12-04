#!/usr/bin/env bash
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/io.github.domingoeloim.ai-cost-compass"
mkdir -p "$dest"
for file in manifest.json Panel.qml SoftSurface.qml Model.js project_scan.py; do
  install -m 644 "$src/$file" "$dest/$file"
done
omarchy plugin validate "$dest"
omarchy-shell shell rescanPlugins
omarchy plugin enable io.github.domingoeloim.ai-cost-compass --section centerEnd
omarchy restart shell

printf 'AI Cost Compass installed at %s\n' "$dest"
