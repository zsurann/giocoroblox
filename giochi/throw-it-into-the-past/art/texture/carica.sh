#!/bin/sh
# Carica le piastrelle che non hanno ancora un numero, lo scrive in assets.json e rigenera le varianti.
cd "$(dirname "$0")" || exit 1
for f in *.png; do
	n=${f%.png}
	[ "$(jq -r --arg n "$n" '.[$n] // 0' assets.json)" = 0 ] || continue
	out=$(bash ../../lavoro/strumenti/upimg.sh "$f" "materia $n"); echo "$out"
	id=$(echo "$out" | grep -o '"[0-9]\{6,\}"' | head -1 | tr -d '"')
	[ -n "$id" ] && jq --arg n "$n" --argjson i "$id" '.[$n] = $i' assets.json >a.tmp && mv a.tmp assets.json
done
python3 make.py
