#!/bin/bash
# THREE=<node_modules con three> owner-run.sh <cartella-uscita>: le foto dell'Owner montato, con i modelli veri di
# art/out/owner.glb. Il simulatore fa girare il gioco, three.js disegna i pezzi: posizioni e versi, non il motore di Roblox.
set -e
QUI=$(dirname "$(realpath "$0")"); GIOCO=$(realpath "$QUI/../../.."); OUT=$(realpath -m "$1"); mkdir -p "$OUT/art/out"
export PATH=$GIOCO/../../.tools/bin:$PATH NODE_PATH=${NODE_PATH:-$(npm root -g)}
cp "$GIOCO/art/out/owner.glb" "$OUT/art/out/"; [ -e "$OUT/art/node_modules" ] || ln -s "$THREE" "$OUT/art/node_modules"
cp "$GIOCO/tests/headless/client/ready.luau" "$GIOCO/tests/headless/client/open.luau" "$OUT/"
{ printf 'local DUMP = '; sed -n '/^local DUMP = \[==\[$/,/^\]==\]$/p' "$QUI/../anteprima/foto.test.luau" | sed 's/^local DUMP = //'; cat "$QUI/owner-film.luau"; } >"$OUT/film.test.luau"
cd "$GIOCO"; mkdir -p build; rojo build -o build/game.rbxl >/dev/null
timeout 1500 rbx-headless --worker --players 2 --seed 1 --duration 0 --datastore-error-rate 0 --datastore-latency 0 --network-latency 0 --simulate-outage 0 --datastore-budget 0 --heap-mib 1024 --assets tests/assets --play --warmup 0 --project build/game.rbxl -- "$OUT/film.test.luau" >"$OUT/film.log" 2>&1 || true
grep -q "FILM FINE" "$OUT/film.log" || { echo "simulazione fallita"; grep -v "^PARTS\|^FRAME\|^FX\|^UI\|Failed to load" "$OUT/film.log" | tail -20 | cut -c1-300; exit 1; }
ART=$OUT/art node "$QUI/owner-shoot.cjs" "$OUT/film.log" "$OUT"
