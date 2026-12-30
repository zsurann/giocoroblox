#!/usr/bin/env python3
"""turno.py 3/12: le prove client del turno 3 su 12, una per riga. Le più lunghe prima, ognuna al turno più scarico."""
import pathlib, sys
game = pathlib.Path(__file__).parent.parent / "giochi/throw-it-into-the-past/tests/headless"
turn, total = map(int, sys.argv[1].split("/"))
assert 1 <= turn <= total, "turno fuori dal totale"
secs = {n: int(s) for n, s in (l.split() for l in (game / "tempi.txt").read_text().splitlines())}
names = [p.name.removesuffix(".test.luau") for p in (game / "client").glob("*.test.luau")]
load = [0] * total
load[0] = 400  # il primo turno fa anche avvio, server e guasti
for name in sorted(names, key=lambda n: (-secs.get(n, 400), n)):
    i = load.index(min(load))
    load[i] += secs.get(name, 400)  # prova nuova: si suppone media
    if i == turn - 1:
        print(name)
