# publish.sh "messaggio": commit, push, pubblica build/game.rbxl (già provato) sul posto privato
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; cd $R; git add -A
git commit -q -m "$1

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_017GfennLzsdTwy8bWLjactG"; git push 2>&1 | tail -1
op=$(curl -sS -X PATCH https://apis.roblox.com/assets/v1/assets/130249087637231 -F 'request={"assetId":"130249087637231","assetType":"Place","published":true};type=application/json' -F "fileContent=@giochi/throw-it-into-the-past/build/game.rbxl;type=application/octet-stream" | jq -r .operationId)
for i in $(seq 20); do sleep 3; r=$(curl -sS https://apis.roblox.com/assets/v1/operations/$op); echo "$r" | grep -q '"done": *true' && break; done; echo "$r" | jq -c '.response | {revisionId,isPublished,m:.moderationResult.moderationState}'
