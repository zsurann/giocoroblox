# dopo le epoche del passato: le scene del futuro; dopo tutte le epoche: compagni, treno e giganti
. /tmp/claude-0/s/381273285968/scratchpad/env.sh
until [ -f $S/cx2/art/era_atlantis.mjs ] && [ -f $S/cx2/art/worlds.mjs ] && ! pgrep -f "scene.sh past" >/dev/null; do sleep 120; done
bash $S/codex/scene.sh future
until [ -f $S/cx2/art/era_end.mjs ]; do sleep 120; done
sleep 900; bash $S/codex/scene.sh fase3
