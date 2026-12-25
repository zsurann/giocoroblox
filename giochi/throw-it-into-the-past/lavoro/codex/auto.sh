# pilota della coda: oggetti, poi epoche; al limite settimanale aspetta l'azzeramento e riparte
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; eval "$(grep '^use()' $S/codex/worker95.sh)"
left(){ while IFS='|' read -r id _; do [ -f $S/cx2/art/era_$id.mjs ] || echo $id; done < $S/codex/eras.txt; }
while :; do
  while pgrep -f "^bash $S/codex/worker" >/dev/null; do sleep 60; done
  pgrep -f "^bash $S/codex/guard.sh" >/dev/null || (bash $S/codex/guard.sh &)
  if [ -s $S/codex/queue.txt ]; then bash $S/codex/worker95.sh & bash $S/codex/worker95.sh & wait
  elif [ -n "$(left)" ]; then bash $S/codex/eras.sh
  else echo "$(date +%T) tutto finito" >> $S/codex/queue.log; exit; fi
  w=$(use secondary.used_percent); r=$(use secondary.resets_at)
  if [ "${w:-0}" -ge 89 ]; then echo "$(date +%T) settimana al $w%: riparto $(date -d @$r '+%d/%m %T')" >> $S/codex/queue.log; sleep $((r-$(date +%s)+60)); else sleep 300; fi
done
