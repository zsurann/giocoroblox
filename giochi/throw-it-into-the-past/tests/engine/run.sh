#!/usr/bin/env bash
# Prova nel motore vero di Roblox, sull'ultima versione pubblicata e senza toccare i salvataggi: run.sh throws|interface|walk|visit|scenes|meshes|languages
# Lì non ci sono grafica né fisica. Al massimo 2 prove insieme.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); out=$(mktemp); trap 'rm -f "$out"' EXIT
if [ "$1" = meshes ] || [ "$1" = languages ]; then cp "$here/$1.luau" "$out"; else python3 "$here/bundle.py" "$here/$1.luau" "$out"; fi
api=https://apis.roblox.com/cloud/v2; place=universes/10793933079/places/130249087637231
for _ in 1 2 3 4 5; do # Roblox accetta 5 richieste al minuto: oltre, rifiuta con un errore senza testo
	reply=$(jq -Rs '{script: ., timeout: "290s"}' "$out" | curl -sS -X POST "$api/$place/luau-execution-session-tasks" -H 'Content-Type: application/json' --data-binary @-)
	task=$(jq -r '.path // empty' <<<"$reply"); [ -n "$task" ] && break
	[ "$(jq -r '.errors[0].message' <<<"$reply")" = "" ] || break
	sleep 20
done
[ -n "$task" ] || { echo "$reply"; exit 1; }
for _ in $(seq 170); do
	state=$(curl -sS "$api/$task")
	case $(jq -r .state <<<"$state") in
	COMPLETE | FAILED | CANCELLED)
		log=$(curl -sS "$api/$task/logs" | jq -r '.luauExecutionSessionTaskLogs[]?.messages[]?')
		echo "$log"; jq -c '{state, error}' <<<"$state"
		[ "$(jq -r .state <<<"$state")" = COMPLETE ] && ! grep -qE "PROBLEMA|NON CI STA|FERMO|manca" <<<"$log"; exit ;;
	esac
	sleep 2
done
echo "tempo scaduto"; exit 1
