# al 95% settimanale ferma ogni lavoro di Codex, anche a metà
. /tmp/claude-0/s/381273285968/scratchpad/env.sh
while :; do for f in $(find ~/.codex/sessions -name '*.jsonl' -mmin -3); do w=$(grep -h '"rate_limits"' $f | tail -1 | jq -r '.payload.rate_limits.secondary.used_percent // 0' | cut -d. -f1); if [ "${w:-0}" -ge 95 ]; then echo "$(date +%T) $w%: fermo tutto" >> $S/codex/queue.log; pkill -f "codex exec"; exit; fi; done; sleep 20; done
