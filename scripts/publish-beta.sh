#!/usr/bin/env bash
# Pubblica build/game.rbxl come nuova versione Published del posto beta,
# via Open Cloud. Uso: scripts/publish-beta.sh giochi/throw-it-into-the-past
#
# Richiede (variabili d'ambiente o file .env nella radice del repo, NON
# committato): ROBLOX_API_KEY, UNIVERSE_ID, PLACE_ID.
# La chiave va creata in Creator Hub > Open Cloud > API Keys, limitata a
# questo Universe e solo allo scope di pubblicazione delle versioni del
# posto. Senza allowlist IP (serve che la chiamata esca da qui), con
# scadenza impostata. Non stampare mai la chiave: questo script non lo fa.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$root/.env" ] && set -a && . "$root/.env" && set +a
: "${ROBLOX_API_KEY:?Manca ROBLOX_API_KEY (variabile ambiente o file .env)}"
: "${UNIVERSE_ID:?Manca UNIVERSE_ID}"
: "${PLACE_ID:?Manca PLACE_ID del posto beta}"
export PATH="$root/.tools/bin:$PATH"
cd "${1:?uso: scripts/publish-beta.sh giochi/<nome>}"

rojo build -o build/game.rbxl

# Verifica di lettura prima di caricare: conferma che la chiave vede
# l'Universe. Se fallisce, non si pubblica nulla.
curl -fsS -H "x-api-key: $ROBLOX_API_KEY" \
	"https://apis.roblox.com/cloud/v2/universes/$UNIVERSE_ID" >/dev/null

echo "Pubblico build/game.rbxl sul posto $PLACE_ID (Universe $UNIVERSE_ID)..."
code=$(curl -sS -o "$root/.publish-response.json" -w '%{http_code}' \
	-X POST -H "x-api-key: $ROBLOX_API_KEY" \
	--data-binary @build/game.rbxl \
	"https://apis.roblox.com/universes/v1/$UNIVERSE_ID/places/$PLACE_ID/versions?versionType=Published")
if [ "$code" != "200" ] && [ "$code" != "201" ]; then
	echo "Pubblicazione fallita: HTTP $code" >&2
	cat "$root/.publish-response.json" >&2
	exit 1
fi
echo "Pubblicata (HTTP $code). Risposta:"
cat "$root/.publish-response.json"
rm -f "$root/.publish-response.json"
