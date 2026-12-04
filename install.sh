#!/usr/bin/env bash
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/maeder.ai-cost-compass"
mkdir -p "$dest"
cp -a "$src/." "$dest/"
rm -rf "$dest/.git" "$dest/tests" "$dest/__pycache__"
omarchy plugin validate "$dest"
omarchy plugin enable maeder.ai-cost-compass --section right
omarchy restart shell

printf 'AI Cost Compass installed at %s\n' "$dest"
