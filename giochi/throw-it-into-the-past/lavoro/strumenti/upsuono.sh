#!/bin/bash
# upsuono.sh file.ogg nome → stampa file id
op=$(curl -sS https://apis.roblox.com/assets/v1/assets -F "request={\"assetType\":\"Audio\",\"displayName\":\"TIITP $2\",\"description\":\"Original sound made for the game Throw It Into The Past\",\"creationContext\":{\"creator\":{\"userId\":\"1152196653\"}}};type=application/json" -F "fileContent=@$1;type=audio/ogg")
id=$(echo "$op" | jq -r '.operationId // empty'); [ -z "$id" ] && { echo "$2 ERRORE $op"; exit 1; }
for i in $(seq 25); do sleep 2; r=$(curl -sS https://apis.roblox.com/assets/v1/operations/$id); [ "$(echo "$r" | jq -r .done)" = true ] && { echo "$2 $(echo "$r" | jq -c '.response.assetId // .error, .response.moderationResult')" | tr '\n' ' '; echo; exit; }; done; echo "$2 in attesa $id"
