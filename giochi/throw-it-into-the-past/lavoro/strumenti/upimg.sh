#!/bin/bash
# upimg.sh file.png nome → stampa nome, numero, revisione
op=$(curl -sS https://apis.roblox.com/assets/v1/assets -F "request={\"assetType\":\"Image\",\"displayName\":\"TIITP $2\",\"description\":\"Original art made for the game Throw It Into The Past\",\"creationContext\":{\"creator\":{\"userId\":\"1152196653\"}}};type=application/json" -F "fileContent=@$1;type=image/png")
id=$(echo "$op" | jq -r '.operationId // empty'); [ -z "$id" ] && { echo "$2 ERRORE $op"; exit 1; }
for i in $(seq 25); do sleep 2; r=$(curl -sS https://apis.roblox.com/assets/v1/operations/$id); [ "$(echo "$r" | jq -r .done)" = true ] && { echo "$2 $(echo "$r" | jq -c '.response.assetId // .error, .response.moderationResult')" | tr '\n' ' '; echo; exit; }; done; echo "$2 in attesa $id"
