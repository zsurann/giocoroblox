# swap.sh id... : mette in nx gli oggetti rifatti da Codex, ricostruisce, carica e annota gli id
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; cd $S/nx
for id in "$@"; do cp $S/cx2/art/n_$id.mjs art/$id.mjs; sed -i -E "s/\b$id: '[a-z]+'/$id: '$id'/" art/build.mjs; done
node art/build.mjs > $S/nx.log 2>&1 || { tail -5 $S/nx.log; exit 1; }
for id in "$@"; do cp art/out/$id.glb $S/up/$id.glb; r=$(cd $S/up; bash up.sh $id "Time Relic $id"); echo "$r"; n=$(echo "$r" | grep -oE '"[0-9]+"' | tr -d '"'); [ -n "$n" ] && node -e "const f='art/assets.json',a=JSON.parse(fs.readFileSync(f));a['$id']=$n;fs.writeFileSync(f,JSON.stringify(a,null,2)+'\n')"; done
node art/build.mjs | grep -E "^($(echo $* | tr ' ' '|')) |triang"
