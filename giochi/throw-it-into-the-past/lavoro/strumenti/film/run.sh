# run.sh nome "CASE"
. /tmp/claude-0/s/381273285968/scratchpad/env.sh; F=$S/film; n=$1; P=$F/p_$n; rm -rf "${P:?}"; mkdir -p $P/tests/headless/client $P/ui; mkdir -p $P/build; cp $F/gioco/game.rbxl $P/build/; cp -r $S/g2/tests/assets $P/tests/; cp $S/g2/tests/headless/client/ready.luau $P/tests/headless/client/
{ echo "local CASE = $2"; cat $F/film.luau; } > $P/tests/headless/client/s.test.luau
cd $P; t=$(date +%s); timeout 2400 $R/.tools/bin/rbx-headless --worker --players 1 --seed 1 --duration 0 --datastore-error-rate 0 --datastore-latency 0 --network-latency 0 --simulate-outage 0 --datastore-budget 0 --heap-mib 1024 --assets tests/assets --screenshots ui --play --warmup 0 --project build/game.rbxl -- tests/headless/client/s.test.luau > $F/$n.txt 2>&1; echo "exit $? $(( $(date +%s)-t ))s"
grep -v "^PARTS\|^FRAME\|Failed to load" $F/$n.txt | cut -c1-300 | head -12
D=$F/out_$n; rm -rf "${D:?}"; ART=$S/gt/art node $F/shoot.cjs $F/$n.txt $D && python3 $F/mix.py $D $P/ui && ffmpeg -v error -y -framerate 30 -i $D/f%04d.jpg -c:v libx264 -crf 20 -pix_fmt yuv420p -movflags +faststart $F/$n.mp4; echo "tutto $(( $(date +%s)-t ))s"; ls -la $F/$n.mp4
