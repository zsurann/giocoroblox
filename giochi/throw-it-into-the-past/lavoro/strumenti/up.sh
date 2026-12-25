#!/bin/bash
# up.sh file nome → stampa file id
cd /tmp/claude-0/s/381273285968/scratchpad/up
op=$(curl -sS https://apis.roblox.com/assets/v1/assets -F "request={\"assetType\":\"Model\",\"displayName\":\"$2\",\"description\":\"3D model for the game Throw It Into The Past\",\"creationContext\":{\"creator\":{\"userId\":\"1152196653\"}}};type=application/json" -F "fileContent=@$1.glb;type=model/gltf-binary")
id=$(echo "$op" | jq -r '.operationId // empty'); [ -z "$id" ] && { echo "$1 ERRORE $op"; exit 1; }
for i in $(seq 25); do sleep 3; r=$(curl -sS https://apis.roblox.com/assets/v1/operations/$id); [ "$(echo "$r" | jq -r .done)" = true ] && { echo "$1 $(echo "$r" | jq -c '.response.assetId // .error, .response.moderationResult')" | tr '\n' ' '; echo; exit; }; done; echo "$1 in attesa $id"
