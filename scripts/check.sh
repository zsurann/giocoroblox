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

if [ -n "${SKIP_HEADLESS:-}" ]; then
	echo "SALTATO: partita simulata (SKIP_HEADLESS impostato)"
elif command -v rbx-headless >/dev/null; then
	# In parallelo: avvio completo, test del server (senza client, veloci), test dei client.
	# tests/assets: modelli finti al posto di quelli caricati su Roblox, se il gioco ne ha.
	assets=()
	[ ! -d tests/assets ] || assets=(--assets tests/assets)
	# timeout esterno sopra quello interno (1200): --timeout da solo
	# non basta, una simulazione appesa non usciva e 'wait' restava
	# bloccato; 1260 lascia che scatti prima il limite di rbx-headless.
	# 1200 e non 900: in parallelo l'avvio completo ha colpito il limite
	# di 900s (run 7, 02:10:25 CET) pur non essendo in errore.
	play() { timeout 1260 rbx-headless --play -p build/game.rbxl --players 2 --timeout 1200 ${assets[@]+"${assets[@]}"} "$@"; }
	sim() { play --fail-on-warn "$@"; }
	sim & pids=($!)
	[ ! -d tests/headless/server ] || { sim --server-only tests/headless/server & pids+=($!); }
	[ ! -d tests/headless/client ] || { sim --heap-mib 512 --screenshots build/screenshots tests/headless/client & pids+=($!); }
	# Guasti simulati: qui gli avvisi sono voluti.
	[ ! -d tests/headless/faults ] || { play --heap-mib 2048 --server-only tests/headless/faults & pids+=($!); }
	# Aspetta tutte: con set -e il primo 'wait' fallito tagliava i log
	# delle altre e nascondeva quale simulazione era lenta o in errore.
	rc=0
	for pid in "${pids[@]}"; do wait "$pid" || rc=1; done
	exit "$rc"
else
	echo "SALTATO: partita simulata (rbx-headless non installato)" >&2
fi
