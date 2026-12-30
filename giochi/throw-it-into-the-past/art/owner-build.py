#!/usr/bin/env python3
"""Monta i pezzi dell'Owner nel gioco. Uso: python3 art/owner-build.py  (dopo art/owner/pezzi.py; Pillow, numpy)
Scrive src/shared/OwnerPieces.luau e art/out/owner.glb (da caricare, con le tacche); con il numero in
art/owner-assets.json scrive anche il modello finto di tests/assets."""

import importlib.util
import json
from pathlib import Path

import numpy as np

ART = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("pets_build", ART / "pets-build.py")
pets = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pets)


def main():
    path = ART / "owner-assets.json"
    asset = json.loads(path.read_text())["owner"] if path.exists() else 0
    path.write_text(json.dumps({"owner": asset}) + "\n")
    meshes, png = pets.read_glb(ART / "owner/out/owner.glb")
    v = lambda a: "{ " + ", ".join(pets.num(x) for x in a) + " }"
    rows, nodes = [], []
    for name, mesh in meshes.items():
        low, high = mesh[0].min(0), mesh[0].max(0)
        rows.append(f"\t{name} = {{ center = {v((low + high) / 2)}, size = {v(np.maximum(high - low, 0.05))} }},")
        nodes.append((f"{name}_1", mesh, 0))
    marks = zip(("mark_o", "mark_x", "mark_y", "mark_z"), np.vstack((np.zeros(3), np.eye(3) * pets.MARK)))
    nodes = [(n, pets.cube(at), None) for n, at in marks] + nodes
    (ART / "out").mkdir(exist_ok=True)
    pets.write_glb(ART / "out/owner.glb", nodes, [(png, {"alphaMode": "OPAQUE"})])
    if asset:
        pets.fixture(ART.parent / f"tests/assets/{asset}.rbxmx", "owner", nodes)
    (ART.parent / "src/shared/OwnerPieces.luau").write_text(f"""--!strict
-- Generato da art/owner-build.py: non modificarlo a mano. I pezzi 3D dell'Owner, "Il Signore del Tempo".
-- `center` e `size` in stud rispetto al perno del pezzo, per un avatar alto 5; `id`: il modello caricato, 0 finche' non c'e'.
-- stylua: ignore start

local Meshes = require("./Meshes")

export type Piece = {{ center: {{ number }}, size: {{ number }} }}

local id: number = {asset}
local pieces: {{ [string]: Piece }} = {{
{chr(10).join(rows)}
}}

-- Come i pet: con il numero i pezzi entrano fra i modelli, Assets li carica.
if id > 0 then
	local models = {{}}
	for name, piece in pieces do
		local c, s = piece.center, piece.size
		Meshes.models[name] = {{ {{ "Tex:FFFFFF", c[1], c[2], c[3], s[1], s[2], s[3] }} }}
		table.insert(models, name)
	end
	table.insert(Meshes.assets, {{ id = id, models = models }})
end

return {{ id = id, pieces = pieces }}
""")
    print(f"{len(rows)} pezzi, {sum(len(m[3]) // 3 for m in meshes.values())} triangoli, numero {asset}")


if __name__ == "__main__":
    main()
