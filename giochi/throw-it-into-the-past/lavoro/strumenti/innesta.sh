# Innesto di Samurai e Atlantide in una copia ($S/e23): codice, modelli di Codex, caricamento, build. Il gioco vero non si tocca finché le prove non passano.
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; set -e; G=$R/giochi/throw-it-into-the-past; W=$S/e23
[ -d $W ] || { cp -r $G $W; (cd $W; patch -sp1 < lavoro/epoche/nxt.patch); }
cp $S/cx2/art/era_samurai.mjs $S/cx2/art/era_atlantis.mjs $S/cx2/art/friends2.mjs $W/art/; cd $W
sed -i "s/^const ERAS = .*;/const ERAS = ['viking', 'samurai', 'atlantis'];/; s/friends: (await import('.\/friends.mjs')).friends })/friends: (await import('.\/friends.mjs')).friends, friends2: PALS2 })/; s/'lands', 'friends'\]/'lands', 'friends', 'friends2']/" art/build.mjs
grep -q "const PALS2" art/build.mjs || sed -i "s#^const ERAS = .*#&\\nconst F2 = (await import('./friends2.mjs')).friends2, PALS2 = Object.fromEntries(['kitsune', 'seahorse', 'salamander'].map(k => ['pal_' + k, F2['pal_' + k]]));#" art/build.mjs
node art/build.mjs | tail -5
for x in samurai:Samurai atlantis:Atlantis friends2:Companions2; do n=${x%%:*}; jq -e --arg n $n '.[$n]' art/assets.json >/dev/null && continue
  cp art/out/$n.glb $S/up/; r=$(bash $S/up/up.sh $n "${x#*:}"); echo "$r"; id=$(echo "$r" | grep -oE '"?[0-9]{10,}"?' | head -1 | tr -d '"'); [ -n "$id" ]; echo "$r" | grep -q Approved || echo "ATTENZIONE: moderazione da guardare"
  jq --arg n $n --argjson i $id '.[$n]=$i' art/assets.json > a.tmp && mv a.tmp art/assets.json; done
node art/build.mjs | tail -3; grep -oE '= "[^"]+"' src/shared/Meshes.luau | sort | uniq -d
