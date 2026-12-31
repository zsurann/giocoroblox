#!/usr/bin/env python3
"""Monta i pezzi della scoperta (art/scoperta/REGIA.md) nel gioco.

Uso: python3 art/scoperta-build.py     (Pillow, numpy)
Legge art/scoperta/out/<gruppo>.glb (un nodo per pezzo, nome del contratto, vertici in stud attorno all'origine del
contratto; una texture). Scrive src/shared/ScenePieces.luau, art/out/scena_<gruppo>.glb (da caricare) e, per i gruppi
con un numero in art/scoperta-assets.json, il modello finto di tests/assets. Chi manca resta un cubo della misura giusta.
"""

import importlib.util
import io
import json
from pathlib import Path

import numpy as np
from PIL import Image

ART = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("pets_build", ART / "pets-build.py")
pets = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pets)

TINTED = {"glyph", "letter"}  # texture grigia semitrasparente: il colore e' MeshPart.Color


def contract():
    """{gruppo: {pezzo: (centro, misura)}}: le misure del contratto, valide finche' il GLB non c'e'."""
    out = {}
    for r in range(1, 7):
        cap = {
            f"cap{r}_top": ((0, 1.25, 0), (5, 2.5, 5)),
            f"cap{r}_bottom": ((0, -1.25, 0), (5, 2.5, 5)),
            f"cap{r}_core": ((0, 0, 2.5), (1.8, 1.8, 0.6)),
            f"cap{r}_ring": ((0, 0, 0), (5.6, 0.6, 5.6)),
        }
        if r >= 4:
            cap[f"cap{r}_wing"] = ((0, 0, 0), (6, 3, 1))
        out[f"capsule_{r}"] = cap
    glyph = {f"d{i}": ((0, 0.5, 0), (0.75, 1, 0.35)) for i in range(10)}
    glyph["dcomma"] = ((0, 0.1, 0), (0.3, 0.45, 0.35))
    glyph["dtext"] = ((0, 0.5, 0), (2.6, 1, 0.35))
    glyph["hand_a"] = glyph["hand_b"] = ((0, 0.75, 0), (0.45, 1.8, 0.2))
    glyph.update({f"shard_{i}": ((0, 0, 0), (1, 0.8, 0.3)) for i in (1, 2, 3)})
    out["glyph"] = glyph
    # lettere e targa (art/scoperta/lettere.py scrive le misure)
    letters = json.loads((ART / "scoperta/lettere.json").read_text())
    out["letter"] = {name: ((c[0], c[1], c[2]), (s[0], s[1], s[2])) for name, (c, s) in letters.items()}
    for r in range(1, 7):
        world = {f"w{r}_{k}": ((0, h / 2, 0), (w, h, w)) for k, w, h in (("a", 3, 8), ("b", 3, 6), ("c", 2, 4), ("d", 4, 12))}
        world[f"w{r}_hero"] = ((0, 10.5, 0), (30, 21, 6))
        out[f"world_{r}"] = world
    out["pod"] = {"pod": ((0, -1.5, 0), (22, 3, 22))}
    return out


def main():
    path = ART / "scoperta-assets.json"
    want = contract()
    ids = json.loads(path.read_text()) if path.exists() else {}
    ids = {g: ids.get(g, 0) for g in want}
    path.write_text(json.dumps(ids, indent=1) + "\n")
    (ART / "out").mkdir(exist_ok=True)
    rows, missing = [], []
    for group, parts in want.items():
        source = ART / "scoperta/out" / ("pod.glb" if group == "pod" else f"{group}.glb")
        meshes, png = {}, None
        if source.exists():
            meshes, png = pets.read_glb(source)
        nodes = []
        for name, (center, size) in parts.items():
            mesh = meshes.get(name)
            if mesh is None:
                missing.append(name)
                pos, normal, uv, index = pets.cube((0, 0, 0), 1)
                mesh = (pos * size + center, normal, uv, index)
            low, high = mesh[0].min(0), mesh[0].max(0)
            c, s = (low + high) / 2, np.maximum(high - low, 0.05)
            v = lambda a: "{ " + ", ".join(pets.num(x) for x in a) + " }"
            rows.append(f'\t{name} = {{ group = "{group}", center = {v(c)}, size = {v(s)} }},')
            nodes.append((f"{name}_1", mesh, 0))
        if png is None:
            continue
        mode = "OPAQUE"
        if group in TINTED:
            png, mode = pets.overlay(Image.open(io.BytesIO(png)), (34, 16, 58)), "BLEND"
        marks = zip(("mark_o", "mark_x", "mark_y", "mark_z"), np.vstack((np.zeros(3), np.eye(3) * pets.MARK)))
        nodes = [(n, pets.cube(at), None) for n, at in marks] + nodes
        pets.write_glb(ART / f"out/scena_{group}.glb", nodes, [(png, {"alphaMode": mode})])
        if ids[group]:
            pets.fixture(ART.parent / f"tests/assets/{ids[group]}.rbxmx", group, nodes)

    groups = "\n".join(f"\t{g} = {n}," for g, n in ids.items())
    (ART.parent / "src/shared/ScenePieces.luau").write_text(f"""--!strict
-- Generato da art/scoperta-build.py: non modificarlo a mano. I pezzi della scoperta del pet (art/scoperta/REGIA.md).
-- `center` e `size` in stud rispetto all'origine del contratto; `groups`: il modello caricato, 0 finche' non c'e'.
-- stylua: ignore start

local Meshes = require("./Meshes")

export type Piece = {{ group: string, center: {{ number }}, size: {{ number }} }}

local pieces: {{ [string]: Piece }} = {{
{chr(10).join(rows)}
}}

local groups: {{ [string]: number }} = {{
{groups}
}}

-- Come i pet: chi ha il numero entra fra i modelli, Assets lo carica.
for group, id in groups do
	if id > 0 then
		local models = {{}}
		for name, piece in pieces do
			if piece.group == group then
				local c, s = piece.center, piece.size
				Meshes.models[name] = {{ {{ "Tex:FFFFFF", c[1], c[2], c[3], s[1], s[2], s[3] }} }}
				table.insert(models, name)
			end
		end
		table.insert(Meshes.assets, {{ id = id, models = models }})
	end
end

return {{ pieces = pieces, groups = groups }}
""")
    print(f"{len(rows)} pezzi, ancora cubi: {len(missing)} {' '.join(missing[:12])}")


if __name__ == "__main__":
    main()
