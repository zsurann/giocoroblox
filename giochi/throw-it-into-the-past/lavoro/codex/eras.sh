# una epoca alla volta, con gli stessi limiti di worker95.sh
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; cd $S/cx2
export CODEX_CA_CERTIFICATE=/root/.ccr/ca-bundle.crt SSL_CERT_FILE=/root/.ccr/ca-bundle.crt
eval "$(grep '^use()' $S/codex/worker95.sh)"
while IFS='|' read -r id name world tints note <&3; do
  [ -f art/era_$id.mjs ] && continue
  w=$(use secondary.used_percent); [ "${w:-0}" -ge 89 ] && { echo "$(date +%T) limite settimanale $w%: fermo prima di $id" >> $S/codex/queue.log; exit; }
  h=$(use primary.used_percent); r=$(use primary.resets_at)
  if [ "${h:-0}" -ge 75 ] && [ "$r" -gt "$(date +%s)" ]; then echo "$(date +%T) limite 5 ore $h%: aspetto $(date -d @$r +%T)" >> $S/codex/queue.log; sleep $((r-$(date +%s)+60)); fi
  ID="$id" NAME="$name" WORLD="$world" TINTS="$tints" NOTE="$note" perl -pe 's/@(ID|NAME|WORLD|TINTS|NOTE)@/$ENV{$1}/g' $S/codex/era-head.txt > $S/codex/era_$id.txt
  echo "$(date +%T) epoca $id inizia ($h%/$w%)" >> $S/codex/queue.log
  timeout 5400 codex exec -m gpt-6.3-astra -c model_reasoning_effort=medium -s workspace-write --skip-git-repo-check -C $S/cx2 -o $S/codex/era_$id.md - < $S/codex/era_$id.txt > $S/codex/era_$id.log 2>&1
  echo "$(date +%T) epoca $id finita: $? ($(use primary.used_percent)%/$(use secondary.used_percent)%)" >> $S/codex/queue.log
done 3< $S/codex/eras.txt
