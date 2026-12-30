#!/bin/bash
# vista.sh <uscita> <pc|telefono|tablet|tv> [schermate...]  -  ALBERO=<altra copia> per fotografare quella
set -e
QUI=$(dirname "$(realpath "$0")"); SCRATCH=${SCRATCH:-/tmp/claude-0/s/345570782772/scratchpad}
OUT=$(realpath -m "$1"); DEV=$2; shift 2
case $DEV in pc|telefono|tablet|tv) ;; *) echo "dispositivo: pc telefono tablet tv"; exit 1;; esac
ALBERO=$(realpath "${ALBERO:-$QUI/../../..}"); [ -d "$ALBERO/giochi/throw-it-into-the-past" ] && ALBERO=$ALBERO/giochi/throw-it-into-the-past
export PATH=$SCRATCH/opt/bin:/home/user/giocoroblox/.tools/bin:$PATH
mkdir -p "$SCRATCH" "$OUT"; C=$(mktemp -d "$SCRATCH/anteprima.XXXXXX"); trap 'rm -rf "$C"' EXIT
tar -C "$ALBERO" --exclude=./art --exclude=./lavoro --exclude=./build -cf - . | tar -xf - -C "$C"
for p in ServerPackages Packages; do [ -e "$C/$p" ] || [ ! -d "/home/user/giocoroblox/giochi/throw-it-into-the-past/$p" ] || cp -r "/home/user/giocoroblox/giochi/throw-it-into-the-past/$p" "$C/"; done
cp "$QUI/foto.test.luau" "$C/tests/headless/client/"
# la pelle 3D (se c'è) si accende solo con PreloadAsync, che nel simulatore fallisce sempre: solo nella copia
[ ! -f "$C/src/client/Skin.luau" ] || sed -i 's/local fine = false/local fine = true/; s/fine = status == Enum.AssetFetchStatus.Success/fine = true/' "$C/src/client/Skin.luau"
{ printf 'return { device = "%s", screens = {' "$DEV"; for s; do printf ' "%s",' "$s"; done; echo ' } }'; } >"$C/tests/headless/client/foto_cfg.luau"
( cd "$C"; mkdir -p build; rojo build -o build/game.rbxl >/dev/null
  # il processo di lavoro lanciato da solo: rbx-headless intero tiene solo 64 KiB di ciò che stampa la prova
  case " $* " in *" scambio "*|"  ") N=2;; *) N=1;; esac
  RBX_FRAME=${RBX_FRAME:-10} timeout 600 stdbuf -oL rbx-headless --worker --players $N --seed 1 --duration 0 --heap-mib 768 --assets tests/assets --play --warmup 0 --project build/game.rbxl -- tests/headless/client/foto.test.luau 2>&1 | python3 -u -c "import sys,time
for l in sys.stdin: print(f'{time.time()-float(sys.argv[1]):.1f} ' + l if l.startswith('@@T') else l, end='')" $(date +%s.%N) >"$OUT/$DEV.log" ) || echo "simulazione fallita: $OUT/$DEV.log"
grep '@@FAIL' "$OUT/$DEV.log" || true
node "$QUI/vista.js" "$OUT" "$DEV" "$ALBERO"
