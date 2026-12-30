#!/bin/bash
# scoperta.sh <cartella-uscita> <N> [N...] [--video] [--pc|--telefono]  -  filma nel simulatore la scoperta del pet "1 su N"
set -e
QUI=$(dirname "$(realpath "$0")"); GIOCO=$(realpath "$QUI/../../..")
VIDEO=0 DEV=pc OUT= NS=()
for a; do case $a in
  --video) VIDEO=1;; --pc) DEV=pc;; --telefono) DEV=telefono;;
  *) if [ -z "$OUT" ]; then OUT=$(realpath -m "$a"); elif [[ $a =~ ^[1-9][0-9]*$ ]]; then NS+=("$a"); else echo "N non valido: $a"; exit 1; fi;;
esac; done
[ ${#NS[@]} -gt 0 ] || { echo "uso: scoperta.sh <cartella-uscita> <N> [N...] [--video] [--pc|--telefono]"; exit 1; }
renice -n 10 $$ >/dev/null
PRINCIPALE=$(dirname "$(git -C "$GIOCO" rev-parse --path-format=absolute --git-common-dir)")
export PATH=$PRINCIPALE/.tools/bin:$GIOCO/../../.tools/bin:$PATH
SVELTO=/tmp/claude-0/s/345570782772/scratchpad/opt/bin; [ ! -x $SVELTO/rbx-headless ] || PATH=$SVELTO:$PATH
export NODE_PATH=$(npm root -g)
mkdir -p "$OUT"; T=$(mktemp -d "$OUT/tmp.XXXXXX"); inizio=$SECONDS

# copia del gioco (senza art), con un attributo che conta le particelle emesse: il simulatore non le tiene
C=$T/gioco; mkdir "$C"
tar -C "$GIOCO" --exclude=./art --exclude=./lavoro --exclude=./build -cf - . | tar -xf - -C "$C"
for p in ServerPackages Packages; do d=$PRINCIPALE/giochi/$(basename "$GIOCO")/$p; [ -e "$C/$p" ] || [ ! -d "$d" ] || cp -r "$d" "$C/"; done
sed -i -E 's/\b([a-z]+):Emit\((.*)\)$/\1:SetAttribute("Emits", (\1:GetAttribute("Emits") or 0) + (\2)); \1:Emit(\2)/' "$C"/src/client/*.luau

# i modelli 3D: art/ rifatta in una copia (build.mjs scrive anche in src/ e tests/), più i pet di Blender già esportati
A=$T/modelli/art; mkdir -p "$T/modelli/src/shared" "$A"; cp -r "$GIOCO/art/." "$A/"
if [ ! -d "$A/node_modules/three" ]; then
  for d in "$PRINCIPALE/giochi/$(basename "$GIOCO")/art" /tmp/claude-0/s/345570782772/scratchpad/uiart/art; do
    [ ! -d "$d/node_modules/three" ] || { ln -s "$d/node_modules" "$A/node_modules"; break; }
  done
  [ -d "$A/node_modules/three" ] || (cd "$A" && npm ci --silent)
fi
(cd "$A" && node build.mjs >"$T/modelli.log" && python3 scoperta-build.py >>"$T/modelli.log")
for w in $(git -C "$GIOCO" worktree list --porcelain | sed -n 's/^worktree //p'); do
  for f in "$w/giochi/$(basename "$GIOCO")"/art/out/pet_*.glb; do
    [ ! -f "$f" ] || [ "$A/out/$(basename "$f")" -nt "$f" ] || cp -p "$f" "$A/out/"
  done
done

(cd "$C" && mkdir -p build && rojo build -o build/game.rbxl >/dev/null)
echo "preparato in $((SECONDS - inizio))s ($T)"

if [ $DEV = pc ]; then W=1280 H=720; else W=844 H=390; fi
for n in "${NS[@]}"; do
  t=$SECONDS; R=$T/$n; mkdir -p "$R"
  { echo "local CASE = { $n, $W, $H, $((VIDEO ? 2 : 9)), \"$DEV\" }"; printf 'local DUMP = '; sed -n '/^local DUMP = \[==\[$/,/^\]==\]$/p' "$GIOCO/lavoro/strumenti/anteprima/foto.test.luau" | sed 's/^local DUMP = //'; cat "$QUI/film.luau"; } >"$C/tests/headless/client/zz_film.test.luau"
  (cd "$C" && timeout 1500 rbx-headless --worker --players 1 --seed 1 --duration 0 --datastore-error-rate 0 --datastore-latency 0 \
    --network-latency 0 --simulate-outage 0 --datastore-budget 0 --heap-mib 1024 --assets tests/assets \
    --play --warmup 0 --project build/game.rbxl -- tests/headless/client/zz_film.test.luau >"$R/film.log" 2>&1) || true
  grep -q "^FILM FINE" "$R/film.log" || { echo "1 su $n: simulazione fallita, vedi $R/film.log"; grep -v "^PARTS\|^FRAME\|^FX\|^UI" "$R/film.log" | tail -15 | cut -c1-300; continue; }
  grep -h "^INFO\|^ERRORE" "$R/film.log" || true
  for pet in $(grep -o 'pet_[a-z]*_1;' "$R/film.log" | sed 's/pet_\(.*\)_1;/\1/' | sort -u); do
    [ -f "$A/out/pet_$pet.glb" ] || { echo "esporto il pet $pet con Blender"; PET_OUT=$T/pet python3 "$A/pets/make.py" "$pet" tutto >"$T/$pet.log" 2>&1 && python3 "$A/pets-build.py" "$T/pet" >>"$T/$pet.log" 2>&1 || echo "pet $pet NON disegnato, vedi $T/$pet.log"; }
  done
  ART=$A node "$QUI/shoot.cjs" "$R/film.log" "$R/3d" $W $H "$GIOCO" $VIDEO
  python3 "$QUI/mix.py" "$R/3d" "$OUT/$DEV-$n" $VIDEO "1 su $n"
  echo "1 su $n: $((SECONDS - t))s"
done
