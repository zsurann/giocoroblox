#!/usr/bin/env bash
# Controlla un gioco: formato, lint e tipi, test Lune, build, partita simulata. Uso: scripts/check.sh giochi/<nome>
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
export PATH="$root/.tools/bin:$PATH"
types="$root/.tools/globalTypes.d.luau"
[ -f "$types" ] || { echo "Manca $types: esegui scripts/setup.sh" >&2; exit 1; }
cd "${1:?uso: scripts/check.sh giochi/<nome>}"

[ ! -f wally.toml ] || wally install
stylua --config-path "$root/stylua.toml" --check src tests
rojo sourcemap default.project.json -o sourcemap.json
luau-lsp analyze --definitions=@roblox="$types" --sourcemap=sourcemap.json --base-luaurc="$root/.luaurc" src
for t in tests/*.luau; do lune run "$t"; done
mkdir -p build
rojo build -o build/game.rbxl

if command -v rbx-headless >/dev/null; then
	rbx-headless --play -p build/game.rbxl --players 2 --fail-on-warn
	[ ! -d tests/headless ] || rbx-headless -p build/game.rbxl tests/headless
else
	echo "SALTATO: partita simulata (rbx-headless non installato)" >&2
fi
