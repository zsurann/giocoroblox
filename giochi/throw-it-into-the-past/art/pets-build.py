#!/usr/bin/env python3
"""Monta i pet fatti in Blender (art/pets/FORMATO) nel gioco.

Uso: python3 art/pets-build.py [cartella con <pet>/]     (Pillow, numpy)
Scrive src/shared/Pets.luau, art/out/pet_<id>.glb (da caricare, uno per pet) e, per i pet che hanno gia' il numero in
art/pets-assets.json, il modello finto di tests/assets.
"""

import io
import json
import os
import re
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ART = Path(__file__).resolve().parent
GAME = ART.parent
MARK = 10  # le tacche di Meshes.mark
STEP = 2  # un fotogramma su due: a 15 al secondo Alive interpola
INK = 0.18  # nell'atlante grigio, sotto e' inchiostro: occhi e contorno
ORDER = ["idle", "passo", "volo", "felice"]


def read_glb(path):
    """{nome: (posizioni nello spazio del modello, normali, uv, indici)} e il PNG incorporato."""
    data = path.read_bytes()
    size = struct.unpack_from("<I", data, 12)[0]
    doc = json.loads(data[20 : 20 + size])
    blob = data[28 + size :]

    def view(index):
        v = doc["bufferViews"][index]
        start = v.get("byteOffset", 0)
        return blob[start : start + v["byteLength"]]

    def array(index):
        a = doc["accessors"][index]
        kind = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}[a["componentType"]]
        wide = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
        assert "byteStride" not in doc["bufferViews"][a["bufferView"]], "attributi intrecciati"
        return np.frombuffer(view(a["bufferView"]), kind, a["count"] * wide, a.get("byteOffset", 0)).reshape(-1, wide)

    meshes = {}
    for node in doc["nodes"]:
        if "mesh" not in node:
            continue
        assert not node.keys() & {"rotation", "scale", "matrix", "children"}, f"{node['name']}: nodo trasformato"
        (p,) = doc["meshes"][node["mesh"]]["primitives"]
        at = p["attributes"]
        meshes[node["name"]] = (
            array(at["POSITION"]) + np.float32(node.get("translation", (0, 0, 0))),
            array(at["NORMAL"]),
            array(at["TEXCOORD_0"]),
            array(p["indices"]).ravel(),
        )
    return meshes, view(doc["images"][0]["bufferView"])


def write_glb(path, nodes, images):
    """nodes: [(nome, mesh, immagine o None)]. Ogni immagine e' un materiale; None e' il bianco delle tacche."""
    blob, views, accessors = bytearray(), [], []

    def add(raw):
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": len(raw)})
        blob.extend(raw)
        blob.extend(b"\0" * (-len(raw) % 4))
        return len(views) - 1

    def accessor(a, kind, shape, **extra):
        accessors.append({"bufferView": add(a.tobytes()), "componentType": kind, "count": len(a), "type": shape, **extra})
        return len(accessors) - 1

    meshes, out = [], []
    for name, (pos, normal, uv, index), image in nodes:
        pos = np.ascontiguousarray(pos, "<f4")
        primitive = {
            "attributes": {
                "POSITION": accessor(pos, 5126, "VEC3", min=pos.min(0).tolist(), max=pos.max(0).tolist()),
                "NORMAL": accessor(np.ascontiguousarray(normal, "<f4"), 5126, "VEC3"),
                "TEXCOORD_0": accessor(np.ascontiguousarray(uv, "<f4"), 5126, "VEC2"),
            },
            "indices": accessor(np.ascontiguousarray(index, "<u4"), 5125, "SCALAR"),
            "material": len(images) if image is None else image,
        }
        out.append({"name": name, "mesh": len(meshes)})
        meshes.append({"name": name, "primitives": [primitive]})
    materials = [
        {"name": f"m{i}", "pbrMetallicRoughness": {"baseColorTexture": {"index": i}, "metallicFactor": 0}, **extra}
        for i, (_, extra) in enumerate(images)
    ]
    doc = {
        "asset": {"version": "2.0"},
        "scene": 0,
        "scenes": [{"nodes": list(range(len(out)))}],
        "nodes": out,
        "meshes": meshes,
        "materials": [*materials, {"name": "tacca", "pbrMetallicRoughness": {"metallicFactor": 0}}],
        "textures": [{"source": i} for i in range(len(images))],
        "images": [{"bufferView": add(png), "mimeType": "image/png"} for png, _ in images],
        "accessors": accessors,
        "bufferViews": views,
        "buffers": [{"byteLength": len(blob)}],
    }
    text = json.dumps(doc, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(text) + len(blob))
        + struct.pack("<II", len(text), 0x4E4F534A)
        + text
        + struct.pack("<II", len(blob), 0x004E4942)
        + blob
    )


def cube(at, side=0.4):
    """Un cubo per le tacche e per i pezzi che portano solo una texture."""
    pos, normal, uv, index = [], [], [], []
    for axis in range(3):
        for sign in (-1, 1):
            n = np.zeros(3)
            n[axis] = sign
            u, v = np.eye(3)[(axis + 1) % 3], np.eye(3)[(axis + 2) % 3]
            base = len(pos)
            for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                pos.append(np.add(at, (n + u * a * sign + v * b) * side / 2))
                normal.append(n)
                uv.append(((a + 1) / 2, (b + 1) / 2))
            index += [base, base + 1, base + 2, base, base + 2, base + 3]
    return np.array(pos), np.array(normal), np.array(uv), np.array(index)


def overlay(grey, ink):
    """MeshPart.Color non tinge una texture, ma si vede dove questa e' trasparente: ombre nere e luci bianche
    semitrasparenti lasciano passare la tinta, e l'inchiostro prende il colore `ink`."""
    light = np.asarray(grey.convert("L"), float) / 255
    middle = float(np.median(light[light > INK]))
    out = np.zeros((*light.shape, 4))
    out[light > middle, :3] = 1
    out[..., 3] = np.where(
        light > middle, (light - middle) / max(1 - middle, 0.05) * 0.85, (middle - light) / max(middle, 0.05) * 0.9
    ).clip(0, 1)
    out[light <= INK] = (*[c / 255 for c in ink], 1)
    png = io.BytesIO()
    Image.fromarray((out * 255).astype(np.uint8), "RGBA").save(png, "PNG")
    return png.getvalue()


num = lambda v: "0" if abs(v) < 5e-4 else f"{round(float(v), 3):g}"


def row(tint, mesh):
    low, high = mesh[0].min(0), mesh[0].max(0)
    return f'{{"{tint}",{",".join(num(v) for v in (*(low + high) / 2, *np.maximum(high - low, 0.05)))}}}'


def pet(folder, ids):
    name = folder.name
    meshes, atlas = read_glb(folder / f"{name}.glb")
    anim = json.loads((folder / f"{name}_anim.json").read_text())
    info = json.loads(p.read_text()) if (p := folder / "info.json").exists() else {"pezzi": {}}
    assert "corpo" in meshes, f"{name}: manca il corpo"
    pieces = sorted(meshes, key=lambda n: (n != "corpo", n))  # il corpo per primo
    color = Image.open(io.BytesIO(atlas)).convert("RGB")
    grey_path = folder / "atlas_grigio.png"
    grey = Image.open(grey_path) if grey_path.exists() else color.convert("L")

    def tint(piece):
        if not info["pezzi"].get(piece, {}).get("neon"):
            return "Tex:FFFFFF"
        pixels, uv = np.asarray(color), meshes[piece][2]
        at = (np.clip(uv, 0, 1) * (color.width - 1, color.height - 1)).astype(int)
        return "Neon:%02X%02X%02X" % tuple(int(v) for v in pixels[at[:, 1], at[:, 0]].mean(0))

    far_path = folder / f"{name}_far.glb"
    far = read_glb(far_path)[0]["far"] if far_path.exists() else None

    # sopra la testa (e la cresta): ciò che porta non tocca corna ne' ciuffi
    head = "testa" if "testa" in meshes else "corpo"
    tops = [head] + [n for n in ("extra",) if n in meshes and meshes[n][0][:, 1].mean() > meshes[head][0][:, 1].mean()]
    top = max(meshes[n][0][:, 1].max() for n in tops)
    middle = (meshes[head][0][:, 2].min() + meshes[head][0][:, 2].max()) / 2

    tracks = []
    for key in sorted(anim["anims"], key=ORDER.index):
        a = anim["anims"][key]
        frames = a["frames"]
        steps = list(range(0, frames, STEP))
        if not a["loop"] and steps[-1] != frames - 1:
            steps.append(frames - 1)
        values = []
        for f in steps:
            for piece in pieces:
                values += (f"{round(v, 2 if i < 3 else 1):g}" for i, v in enumerate(a["pieces"][piece][f]))
        values = " ".join("0" if v == "-0" else v for v in values)
        tracks.append(
            f"\t\t{key} = {{ secs = {num(frames / anim['fps'])}, loop = {str(a['loop']).lower()}, "
            f'samples = {len(steps)}, data = "{values}" }},'
        )

    out = ART / "out"
    out.mkdir(exist_ok=True)
    nodes = [(n, cube(at), None) for n, at in zip(("mark_o", "mark_x", "mark_y", "mark_z"), np.vstack((np.zeros(3), np.eye(3) * MARK)))]
    nodes += [(f"pet_{name}_{i + 1}", meshes[n], 0) for i, n in enumerate(pieces)]
    if far is not None:
        nodes.append((f"pet_{name}_far_1", far, 0))
    images = [(atlas, {"alphaMode": "OPAQUE"})]
    skins = []
    for index, ink in enumerate(((34, 16, 58), (255, 79, 163), (255, 196, 61))):  # chiara, Paradox, Eclipse
        nodes.append((f"pet_{name}_tint_{index + 1}", cube((0, -5 - index, 0)), len(images)))
        images.append((overlay(grey, ink), {"alphaMode": "BLEND"}))
        skins.append(row("Tex:FFFFFF", nodes[-1][1]))
    write_glb(out / f"pet_{name}.glb", nodes, images)

    number = ids.get(name, 0)
    if number:
        fixture(GAME / f"tests/assets/{number}.rbxmx", name, nodes)

    rows = ",\n".join("\t\t" + row(tint(n), meshes[n]) for n in pieces)
    return f"""Pets.{name} = {{
	id = {number},
	seat = {{ {num(top + 0.12)}, {num(middle)} }},
	names = {{ {", ".join(f'"{n}"' for n in pieces)} }},
	pieces = {{
{rows},
	}},
	far = {row("Tex:FFFFFF", far) if far is not None else "nil"},
	tints = {{ {", ".join(skins)} }},
	anims = {{
{chr(10).join(tracks)}
	}},
}}"""


def fixture(path, name, nodes):
    """La copia finta per il simulatore, girata e ingrandita come in build.mjs: si prova anche il raddrizzamento."""
    scale, items = 3.57, []
    for node, mesh, image in nodes:
        low, high = mesh[0].min(0), mesh[0].max(0)
        c, s = (low + high) / 2 * scale, np.maximum(high - low, 0.05) * scale
        texture = "" if image is None else f'<Content name="TextureID"><url>rbxassetid://{900 + image}</url></Content>'
        items.append(
            f'<Item class="MeshPart" referent="{node}"><Properties><string name="Name">{node}</string>{texture}'
            f'<Vector3 name="size"><X>{num(s[0])}</X><Y>{num(s[1])}</Y><Z>{num(s[2])}</Z></Vector3>'
            f'<CoordinateFrame name="CFrame"><X>{num(-c[0] + 7)}</X><Y>{num(c[1] + 3)}</Y><Z>{num(-c[2])}</Z>'
            "<R00>-1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12>"
            "<R20>0</R20><R21>0</R21><R22>-1</R22></CoordinateFrame></Properties></Item>"
        )
    path.write_text(
        f'<roblox version="4"><Item class="Model" referent="M"><Properties><string name="Name">pet_{name}</string></Properties>\n'
        + "\n".join(items)
        + "\n</Item></roblox>\n"
    )


def main():
    source = Path(sys.argv[1] if len(sys.argv) > 1 else os.environ["PET_OUT"])
    ids = json.loads(p.read_text()) if (p := ART / "pets-assets.json").exists() else {}
    folders = sorted(f for f in source.iterdir() if (f / f"{f.name}_anim.json").exists())
    assert folders, f"nessun pet in {source}"
    # i pet che non sono in `source` restano com'erano: se ne puo' rifare o aggiungere uno solo
    target = GAME / "src/shared/Pets.luau"
    old = target.read_text() if target.exists() else ""
    blocks = {m[1]: m[0] for m in re.finditer(r"^Pets\.(\w+) = \{$.*?^\}$", old, re.M | re.S)}
    blocks.update((f.name, pet(f, ids)) for f in folders)
    blocks = "\n".join(blocks[name] for name in sorted(blocks))
    target.write_text(f"""--!strict
-- Generato da art/pets-build.py: non modificarlo a mano. I pet fatti in Blender; chi non ha il numero resta quello vecchio.
-- stylua: ignore start
-- `data`: per ogni campione, per ogni pezzo nell'ordine di `names`, x y z e tre gradi (CFrame.fromEulerAnglesXYZ) sul riposo.

local Meshes = require("./Meshes")

export type Anim = {{ secs: number, loop: boolean, samples: number, data: string }}
export type Pet = {{
	id: number, -- il modello caricato; 0 finche' non c'e'
	seat: {{ number }}, -- dove posa cio' che porta: altezza e avanti, sopra la testa
	names: {{ string }},
	pieces: {{ {{ any }} }},
	far: {{ any }}?,
	tints: {{ {{ any }} }}, -- tre pezzi che portano solo la texture per le materie rare: chiara, Paradox, Eclipse
	anims: {{ [string]: Anim }},
}}

local Pets: {{ [string]: Pet }} = {{}}

{blocks}

-- Chi ha il numero entra fra i modelli: Assets lo carica e ModelBuilder lo monta come gli altri.
for name, pet in Pets do
	if pet.id > 0 then
		local model = `pet_{{name}}`
		local models = {{ model, `{{model}}_tint` }}
		Meshes.models[model], Meshes.models[`{{model}}_tint`] = pet.pieces, pet.tints
		if pet.far then
			Meshes.models[`{{model}}_far`] = {{ pet.far }}
			table.insert(models, `{{model}}_far`)
		end
		table.insert(Meshes.assets, {{ id = pet.id, models = models }})
	end
end

return Pets
""")
    print("pet:", " ".join(f.name for f in folders))
    print("caricare art/out/pet_<id>.glb (assetType Model), numeri in art/pets-assets.json, poi rilanciare questo script")


if __name__ == "__main__":
    main()
