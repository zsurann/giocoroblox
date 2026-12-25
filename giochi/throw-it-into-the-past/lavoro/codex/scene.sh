# scene.sh past|future : le scene giganti, con gli stessi limiti della coda
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; cd $S/cx2; export CODEX_CA_CERTIFICATE=/root/.ccr/ca-bundle.crt SSL_CERT_FILE=/root/.ccr/ca-bundle.crt
eval "$(grep '^use()' $S/codex/worker95.sh)"
while :; do [ "$(use secondary.used_percent)" -ge 92 ] && { echo "$(date +%T) scene $1: settimana quasi finita, fermo" >> $S/codex/queue.log; exit; }
  h=$(use primary.used_percent); r=$(use primary.resets_at); [ "${h:-0}" -ge 85 ] && [ "$r" -gt "$(date +%s)" ] && { sleep $((r-$(date +%s)+20)); continue; }
  echo "$(date +%T) scene $1 inizia ($h%)" >> $S/codex/queue.log
  timeout 5400 codex exec -m gpt-6.3-astra -c model_reasoning_effort=medium -s workspace-write --skip-git-repo-check -C $S/cx2 -o $S/codex/scene_$1.md - < $S/codex/scene_$1.txt > $S/codex/scene_$1.log 2>&1; c=$?
  echo "$(date +%T) scene $1: $c ($(use primary.used_percent)%/$(use secondary.used_percent)%)" >> $S/codex/queue.log; [ $c = 0 ] && exit; sleep 600; done
