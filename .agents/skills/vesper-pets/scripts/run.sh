#!/usr/bin/env bash
set -euo pipefail
tools=$(cd "$(dirname "$0")" && pwd)
root=$(git -C "$tools" rev-parse --show-toplevel)
game="$root/giochi/throw-it-into-the-past"
out="$root/.tools/vesper"
mkdir -p "$out/art" "$out/motion"
cd "$out"
cp "$game"/art/{*.mjs,package*.json} art/
cp "$tools"/*.mjs art/
sig=$(sha256sum art/package-lock.json | cut -d' ' -f1)
if [[ ! -d art/node_modules/three || $(cat deps 2>/dev/null || true) != "$sig" ]];then
 (cd art && npm ci --ignore-scripts --no-audit --no-fund)
 echo "$sig" >deps
fi
python3 "$tools/catalog.py" "$game"
node art/export.mjs "${1:-}" > models.log
python3 "$tools/bounds.py"
"$root/.tools/bin/lune" run "$tools/test.luau" "$game"
blender -b -t 3 --python-exit-code 1 -P "$tools/build.py" > render.log 2>&1 || { tail -12 render.log;exit 1; }
python3 "$tools/board.py"
if [[ ${MOVIE:-0} == 1 ]];then
 blender -b Throw.blend -t 3 --python-exit-code 1 -P "$tools/movie.py" > motion.log 2>&1 || { tail -12 motion.log;exit 1; }
 ffmpeg -y -loglevel error -framerate 12 -pattern_type glob -i 'motion/*.png' -vf fps=24 -c:v libx264 -crf 16 -pix_fmt yuv420p -movflags faststart Throw-Motion.mp4
fi
echo "$out"
