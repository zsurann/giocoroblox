# uso: luau.sh file.luau → esegue nel motore vero di Roblox
U=https://apis.roblox.com/cloud/v2; P=universes/10793933079/places/130249087637231
r=$(jq -Rs '{script:., timeout:"120s"}' "$1" | curl -sS -X POST "$U/$P/luau-execution-session-tasks" -H 'Content-Type: application/json' --data-binary @-)
p=$(echo "$r" | jq -r '.path // empty'); [ -n "$p" ] || { echo "$r"; exit 1; }
for i in $(seq 60); do s=$(curl -sS "$U/$p"); case $(echo "$s" | jq -r .state) in COMPLETE|FAILED|CANCELLED) echo "$s" | jq -c '{state,output,error}'; curl -sS "$U/$p/logs" | jq -r '.luauExecutionSessionTaskLogs[]?.messages[]?' | head -80; exit;; esac; sleep 2; done
