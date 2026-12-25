# rimette in moto Codex dopo un riavvio della macchina; se un programma gira già non lo raddoppia
. /tmp/claude-0/s/381273285968/scratchpad/env.sh
up(){ pgrep -f "^bash $1" >/dev/null || { setsid nohup bash "$@" >> $S/codex/start.log 2>&1 </dev/null & echo "riavviato $1"; }; }
rm -f $S/cx2/STOP $S/cx2/req/*.run
up $S/codex/guard.sh; up $S/render-loop.sh $S/cx2 $S
[ -n "$1" ] && up $S/codex/scene.sh "$1" # es. start.sh portal
