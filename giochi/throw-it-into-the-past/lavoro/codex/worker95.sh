# prende un oggetto alla volta dalla coda; si ferma se il piano ChatGPT si avvicina al limite (lascia un margine all'utente)
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; Q=$S/codex/queue.txt; cd $S/cx2
export CODEX_CA_CERTIFICATE=/root/.ccr/ca-bundle.crt SSL_CERT_FILE=/root/.ccr/ca-bundle.crt
use(){ f=$(for x in $(ls -t ~/.codex/sessions/*/*/*/*.jsonl | head -8); do grep -h '"rate_limits"' $x | tail -1 | grep -q '"used_percent"' && { echo $x; break; }; done); w=${1%%.*}; grep -h '"rate_limits"' $f | tail -1 | jq -r --arg w "$w" --arg k "${1#*.}" '.payload.rate_limits[$w] | if $k=="used_percent" and (.resets_at // 0) <= now then 0 else (.[$k] // 0) end' 2>/dev/null | cut -d. -f1; }
while :; do
  w=$(use secondary.used_percent); [ "${w:-0}" -ge "${MAX:-93}" ] && { echo "$(date +%T) limite settimanale $w%: fermo" >> $S/codex/queue.log; exit; }
  h=$(use primary.used_percent); r=$(use primary.resets_at)
  if [ "${h:-0}" -ge 88 ] && [ "$r" -gt "$(date +%s)" ]; then echo "$(date +%T) limite 5 ore $h%: aspetto $(date -d @$r +%T)" >> $S/codex/queue.log; sleep $((r-$(date +%s)+60)); fi
  l=$(flock $Q bash -c "head -1 $Q; sed -i 1d $Q"); [ -n "$l" ] || { echo "$(date +%T) coda finita" >> $S/codex/queue.log; exit; }
  id=${l%%|*}; what=${l#*|}; sed "s/@ID@/$id/g; s/@WHAT@/$what/g" $S/codex/obj-head.txt > $S/codex/n_$id.txt
  echo "$(date +%T) $id inizia ($h%/$w%)" >> $S/codex/queue.log
  timeout 3600 codex exec -m gpt-6.3-astra -c model_reasoning_effort=medium -s workspace-write --skip-git-repo-check -C $S/cx2 -o $S/codex/n_$id.md - < $S/codex/n_$id.txt > $S/codex/n_$id.log 2>&1
  c=$?; [ $c = 0 ] || { echo "$(date +%T) $id non riuscito ($c): torna in coda" >> $S/codex/queue.log; flock $Q bash -c "echo '$l' >> $Q"; sleep 600; continue; }
  echo "$(date +%T) $id finito: $? ($(use primary.used_percent)%/$(use secondary.used_percent)%)" >> $S/codex/queue.log
done
