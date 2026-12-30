"""Porta nel gioco le misure del foglio: `python3 art/ui3d/al-gioco.py <id immagine>` scrive src/client/Chrome.luau.
Senza id tiene quello che c'e' gia'."""
import json, re, sys
from pathlib import Path
G = Path(__file__).resolve().parents[2]; out = G / 'src/client/Chrome.luau'
ident = sys.argv[1] if len(sys.argv) > 1 else re.search(r'assetid://(\d+)', out.read_text())[1]
rows = []
for name, p in sorted(json.loads((G / 'art/ui3d/chrome.json').read_text()).items()):
    cut = p.get('slice')
    rows.append(f"\t{name} = {{ {p['x']}, {p['y']}, {p['w']}, {p['h']}" + (', ' + ', '.join(map(str, cut)) if cut else '') + ' },')
out.write_text(f'''--!strict
-- Generato da art/ui3d/al-gioco.py: non si modifica a mano.
-- Ogni pezzo: x, y, larghezza, altezza e, se si allunga, i bordi fermi (sinistra, alto, destra, basso).
local pieces: {{ [string]: {{ number }} }} = {{
''' + '\n'.join(rows) + f'\n}}\n\nreturn {{ sheet = "rbxassetid://{ident}", pieces = pieces }}\n')
