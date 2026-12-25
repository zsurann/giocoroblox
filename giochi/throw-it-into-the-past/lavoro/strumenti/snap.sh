# prove su una fotografia del gioco: intanto si può continuare a scrivere
. /tmp/claude-0/s/381273285968/scratchpad/env.sh
W=$S/run; rm -rf $W; mkdir -p $W/build/screenshots; cp -r tests $W/; cp build/game.rbxl $W/build/; cp -r $R/.luaurc $W/ 2>/dev/null; cd $W
rm -f $S/t/done.txt $S/t/c_*.txt
run(){ [ $1 = server ] && $b --fail-on-warn --server-only tests/headless/server > $S/t/c_server.txt 2>&1 || { [ $1 != server ] && $b --fail-on-warn --screenshots build/screenshots tests/headless/client/$1.test.luau > $S/t/c_$1.txt 2>&1; }; echo "$1 $? $(date +%T)" >> $S/t/done.txt; }
export -f run; b="${b/--timeout 900/--timeout 2400}"; export b S
(echo server; ls -S tests/headless/client/*.test.luau | xargs -n1 basename | sed 's/.test.luau//') | xargs -P 4 -I{} bash -c 'run {}'
echo FINE >> $S/t/done.txt; cat $S/t/done.txt; for f in $S/t/c_*.txt; do grep -q "^FAIL" $f && { echo "== $f"; grep -v Simulation $f | head -9; }; done
