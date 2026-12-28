#!/usr/bin/env bash
# Pubblica build/game.rbxl come nuova versione pubblicata del posto beta,
# via Open Cloud (PATCH /assets/v1/assets/{placeId}, flusso asincrono).
# Uso: scripts/publish-beta.sh giochi/throw-it-into-the-past
#
# Richiede (variabili d'ambiente o file .env nella radice del repo, NON
# committato): ROBLOX_API_KEY, PLACE_ID.
# La chiave va creata in Creator Hub > API Keys, sotto l'account utente
# (non di gruppo), API system "universe" sul gioco, operazione "publish"
# (scope universe:publish), senza restrizioni IP. Questo script non la
# stampa mai.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$root/.env" ] && set -a && . "$root/.env" && set +a
: "${ROBLOX_API_KEY:?Manca ROBLOX_API_KEY (variabile ambiente o file .env)}"
: "${PLACE_ID:?Manca PLACE_ID del posto beta}"
[[ "$PLACE_ID" == 130249087637231 ]] || { echo "Destinazione diversa dalla beta prevista" >&2; exit 1; }
command -v python3 >/dev/null || { echo "Manca python3, serve per leggere le risposte JSON." >&2; exit 1; }
export PATH="$root/.tools/bin:$PATH"
cd "${1:?uso: scripts/publish-beta.sh giochi/<nome>}"

# Senza SKIP_BUILD si ricompila; con SKIP_BUILD=1 si pubblica il build/game.rbxl
# gia' presente (quello verificato da `fast` e conservato come artefatto).
if [ -z "${SKIP_BUILD:-}" ]; then
	rojo build -o build/game.rbxl
fi

response=$(mktemp)
trap 'rm -f "$response"' EXIT
echo "Pubblico build/game.rbxl sul posto $PLACE_ID..."
code=$(curl -sS -o "$response" -w '%{http_code}' \
	-X PATCH -H "x-api-key: $ROBLOX_API_KEY" \
	--form "request={\"assetId\": $PLACE_ID, \"assetType\": \"Place\", \"published\": true}" \
	--form 'fileContent=@build/game.rbxl;type=application/octet-stream' \
	"https://apis.roblox.com/assets/v1/assets/$PLACE_ID")
if [ "$code" != "200" ] && [ "$code" != "202" ]; then
	echo "Upload rifiutato: HTTP $code" >&2
	cat "$response" >&2
	exit 1
fi
op=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("path", ""))' "$response")
case "$op" in
	operations/*) ;;
	*) echo "Risposta senza Operation ID:" >&2; cat "$response" >&2; exit 1 ;;
esac
echo "Upload accettato, operazione $op: attendo la pubblicazione..."
for i in $(seq 1 30); do
	curl -fsS -H "x-api-key: $ROBLOX_API_KEY" \
		"https://apis.roblox.com/assets/v1/$op" -o "$response" || exit 1
	if python3 - "$response" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
if not d.get("done"):
    sys.exit(3)
if "error" in d:
    print("Pubblicazione fallita:", json.dumps(d["error"], indent=2), file=sys.stderr)
    sys.exit(2)
r = d.get("response", {})
if r.get("isPublished") is not True or not r.get("revisionId"):
    sys.exit("Versione pubblicata non confermata da Roblox")
print(f"Pubblicata: revisionId={r.get('revisionId')} isPublished={r.get('isPublished')}")
PY
    then
        exit 0
    else
        status=$?
        [ "$status" = 3 ] || exit "$status"
    fi
    sleep 10
done
echo "Timeout: pubblicazione non confermata" >&2
exit 1
