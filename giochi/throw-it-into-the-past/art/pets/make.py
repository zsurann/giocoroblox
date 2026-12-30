"""Un comando per pet: python3 art/pets/make.py <pet> [forma|foglio|tutto|gif]

forma  bozza in pochi secondi: solo le forme, 4 lati, muso e occhi chiusi.
foglio texture vera, foglio completo (anche 8 fotogrammi e 1x/3x) e controlli.
tutto  foglio + GLB, versione lontana, atlante grigio, JSON delle animazioni, info.json.
gif    le animazioni in movimento, da mostrare all'utente.
Uscita in $PET_OUT/<pet>/ (formato: vedi la skill pet-blender).
"""

import glob
import os
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
os.environ.setdefault("OMP_NUM_THREADS", "2")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "2")
try:
    import bpy
except ModuleNotFoundError:  # il python di sistema non ha bpy: si riparte con quello che ce l'ha
    found = [os.environ.get("PET_PY", "")] + glob.glob("/tmp/claude-*/*/*/scratchpad/blender/venv/bin/python")
    for py in found:
        if py and Path(py).exists() and py != sys.executable:
            os.execv(py, [py, __file__, *sys.argv[1:]])
    sys.exit("manca bpy: python3 -m venv DIR && DIR/bin/pip install bpy numpy pillow, poi PET_PY=DIR/bin/python")

import importlib
import json

import numpy as np
from mathutils.bvhtree import BVHTree
from PIL import Image, ImageDraw

sys.path.insert(0, str(HERE))
sys.dont_write_bytecode = True
import lib
import rigs

MAX_TRI, MAX_FAR, MAX_PIECES, STUDS = 10000, 1200, 9, 1.6  # 1.6 = BODY in ModelBuilder


def check(rig, pieces, objs, stats, lod):
    errors = []
    tri = sum(s[0] for s in stats.values())
    if tri > MAX_TRI:
        errors.append(f"{tri} triangoli, massimo {MAX_TRI}")
    if lod and lod[1] > MAX_FAR:
        errors.append(f"versione lontana {lod[1]} triangoli, massimo {MAX_FAR}")
    if len(pieces) > MAX_PIECES:
        errors.append(f"{len(pieces)} pezzi, massimo {MAX_PIECES}")
    lo = np.min([s[2] for s in stats.values()], 0)
    hi = np.max([s[3] for s in stats.values()], 0)
    old = json.loads((HERE / "vecchie_misure.json").read_text()).get(NAME)
    if old:
        olo, ohi = np.array(old["min"]), np.array(old["max"])
        if abs(lo[1] - olo[1]) > 0.05:
            errors.append(f"base a y={lo[1]:.2f}, deve stare a {olo[1]:.2f}")
        for label, new, was in (("altezza", hi[1] - lo[1], ohi[1] - olo[1]), ("larghezza massima", max(hi[0] - lo[0], hi[2] - lo[2]), max(ohi[0] - olo[0], ohi[2] - olo[2]))):
            if abs(new / was - 1) > 0.1:
                errors.append(f"{label} {new:.2f}, il modello vecchio e' {was:.2f} (tolleranza 10%)")
    elif abs(lo[1]) > 0.05:
        errors.append(f"base a y={lo[1]:.2f}, deve stare a 0")
    if "palpebre" in stats:  # a riposo sono arretrate: gli occhi stanno davanti al centro
        a, b = stats["palpebre"][2], stats["palpebre"][3]
        if (a[2] + b[2]) / 2 - rig.lid[2] <= (lo[2] + hi[2]) / 2:
            errors.append("il pet non guarda +Z (gli occhi stanno dietro il centro)")
    errors += holes(rig, pieces) + ([] if lib.DRAFT else loose(pieces))  # in bozza le punte sottili si spezzano
    return errors, tri, lo, hi


def loose(pieces):
    """Isole che non toccano nulla: un'unghia, una punta o un ciuffo che galleggiano accanto al loro pezzo."""
    errors = []
    for name, p in pieces.items():
        if name in ("palpebre", "extra") or p.get("vola"):  # extra: dischi e aureole stanno su altri pezzi
            continue
        islands = []  # (punti, albero, riquadro)
        for b in p["blobs"]:
            if isinstance(b, lib.Patch):
                continue
            _, same = np.unique(np.round(b.V, 4), axis=0, return_inverse=True)
            root = np.arange(same.max() + 1)

            def find(i):
                while root[i] != i:
                    root[i] = i = root[root[i]]
                return i

            tri = same.reshape(-1)[b.F]
            for f in tri:
                for k in (1, 2):
                    root[find(f[k])] = find(f[0])
            label = np.array([find(f[0]) for f in tri])
            for c in np.unique(label):
                used, faces = np.unique(b.F[label == c], return_inverse=True)
                pts = b.V[used]
                islands.append((pts, BVHTree.FromPolygons(pts.tolist(), faces.reshape(-1, 3).tolist()), b.sdf))

        def touch(a, b):
            return bool(a[1].overlap(b[1])) or min(b[1].find_nearest(q)[3] for q in a[0]) < 0.012 or (b[2](a[0]) < -0.02).all()

        if not islands:
            continue
        joined = {max(range(len(islands)), key=lambda i: len(islands[i][0]))}
        grew = True
        while grew:
            grew = False
            for i in range(len(islands)):
                if i not in joined and any(touch(islands[i], islands[j]) or touch(islands[j], islands[i]) for j in joined):
                    joined.add(i)
                    grew = True
        for i in set(range(len(islands))) - joined:
            errors.append(f"in '{name}' un elemento e' staccato, intorno a {np.round(islands[i][0].mean(0), 2)}: fallo nascere dentro il pezzo")
    return errors


def holes(rig, pieces):
    """Ogni pezzo deve restare infilato in quello che lo regge, in tutti i fotogrammi."""
    errors = []
    for name, p in pieces.items():
        base = rig.parent[name] or "corpo"
        if name in ("corpo", "palpebre") or base not in pieces or p.get("vola"):
            continue  # "vola": True per cio' che sta staccato apposta (aureole, pianetini)
        pts = np.concatenate([b.V for b in p["blobs"]])
        solid = [b.sdf for b in pieces[base]["blobs"] if isinstance(b, lib.Blob) and not isinstance(b, lib.Patch)]
        inside = lambda q: np.min([s(q) for s in solid], 0) < -0.01
        joint = pts[inside(pts)]
        if len(joint) < 3:
            errors.append(f"'{name}' non e' attaccato a '{base}': deve affondarci dentro")
            continue
        worst = (1.0, "", 0)
        for anim, n in rig.anims.items():
            for f in range(0, n, 2):
                m = rig.at(anim, f)
                rel = np.linalg.inv(m[base]) @ m[name]
                share = inside(joint @ rel[:3, :3].T + rel[:3, 3]).mean()
                if share < worst[0]:
                    worst = (share, anim, f)
        if worst[0] < 0.12:
            errors.append(f"buco fra '{name}' e '{base}' in {worst[1]} al fotogramma {worst[2]}: affonda di piu' il pezzo o metti il perno sulla giuntura")
    return errors


def place(rig, objs, mats, scale=1.0, at=(0, 0, 0)):
    M = np.array(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)), float)
    for n, ob in objs.items():
        d = rigs.T(at) @ np.diag((scale, scale, scale, 1)) @ mats[n] @ rigs.T(np.array(rig.pieces[n]["pivot"], float))
        ob.matrix_world = lib.Matrix((M @ d @ M.T).tolist())


def character():
    """Personaggio Roblox a blocchi alto 5 studs."""
    parts = []
    for size, pos, color in (
        ((0.95, 2, 1), (-0.5, 1, 0), "2E7D32"), ((0.95, 2, 1), (0.5, 1, 0), "2E7D32"), ((2, 2, 1), (0, 3, 0), "1E88E5"),
        ((0.95, 2, 1), (-1.5, 3, 0), "F5CD30"), ((0.95, 2, 1), (1.5, 3, 0), "F5CD30"), ((1.1, 1.0, 1.1), (0, 4.5, 0), "F5CD30"),
        ((0.13, 0.2, 0.02), (-0.22, 4.62, 0.56), "151515"), ((0.13, 0.2, 0.02), (0.22, 4.62, 0.56), "151515"), ((0.45, 0.08, 0.02), (0, 4.27, 0.56), "151515"),
    ):
        bpy.ops.mesh.primitive_cube_add(size=1)
        o = bpy.context.object
        o.scale, o.location = (size[0], size[2], size[1]), lib.B(pos)
        o.data.materials.append(lib.toon("c", color=(*(lib.rgb(color) ** 2.2), 1)))
        parts.append(o)
    return parts


def sheet(out, rig, objs, lod, res, full):
    """Foglio di controllo in una sola immagine."""
    lib.setup(res, 4 if lib.DRAFT else 8)

    def cell(title, mats, wide=1, **cam):
        place(rig, objs, mats)
        img = lib.backdrop((res, res))
        img.alpha_composite(lib.shoot(out / "tmp.png", res=res, **{"dist": 13.0, "target": (0, 1.75, 0), **cam}))
        lib.label(img, title, (res // 2, 6), res // 18)
        return img

    rest = rig.matrices({})
    top = lib.V(*rig.pieces.get("palpebre", {"pivot": (0, 2, 0.8)})["pivot"])
    face = {"target": (0, top[1] - 0.2, 0.4), "dist": 7.0}
    cells = [cell("davanti", rest, yaw=0), cell("tre quarti", rest, yaw=32), cell("lato", rest, yaw=90), cell("dietro", rest, yaw=180),
             cell("muso", rest, yaw=12, pitch=4, **face), cell("occhi chiusi", rig.matrices({"palpebre": (rig.blink(1), (0, 0, 0))}), yaw=12, pitch=4, **face)]
    if full:
        moves = [("idle", 40), ("idle", 65), ("felice", 52), ("passo", 0.18), ("passo", 0.45), ("passo", 0.72), ("felice", 8), ("felice", 24), ("felice", 43)]
        moves.append(("volo", 0.25) if rig.flies else ("passo", 0.95))
        for anim, f in moves:
            f = int(f * rig.anims[anim]) if f < 1 else min(f, rig.anims[anim] - 1)
            cells.append(cell(f"{anim} {f}", rig.at(anim, f), yaw=30, dist=14.5, target=(0, 2.3, 0)))
    cols = 4 if full else 3
    rows = (len(cells) + cols - 1) // cols
    page = Image.new("RGB", (cols * res, rows * res + (res * 2 if full else 0)), (40, 20, 70))
    for i, c in enumerate(cells):
        page.paste(c.convert("RGB"), (i % cols * res, i // cols * res))
    if full:  # 1x e 3x accanto a un personaggio di 5 studs, e la versione lontana
        man = character()
        W, H = cols * res, res * 2
        s = bpy.context.scene
        s.render.resolution_x, s.render.resolution_y = W, H
        width = 5.0 * STUDS
        xs = (3 + width / 2, 3 + width + 1 + width * 1.5)
        total = xs[1] + width * 1.5 + 2
        cam = dict(yaw=0, pitch=5, target=(total / 2 - 2, 8.3, 0), dist=total * 85 / 36 * 1.05)
        layers = []
        for i, (size, x) in enumerate(zip((1, 3), xs)):
            place(rig, objs, rest, scale=STUDS * size, at=(x, 0, 0))
            for o in man:
                o.hide_render = i != 0
            layers.append(lib.shoot(out / "tmp.png", **cam))
        img = lib.backdrop((W, H), top=(90, 40, 190), bottom=(255, 150, 90))
        d = ImageDraw.Draw(img, "RGBA")
        d.rectangle((0, lib.screen((total / 2, 0, 0))[1], W, H), fill=(255, 196, 60, 255))
        for layer in layers:
            img.alpha_composite(layer)
        for size, x in zip((1, 3), xs):
            px, py = lib.screen((x, 0, 0))
            lib.label(img, f"{size}x", (px, py + 20), res // 12)
        for o in man:
            bpy.data.objects.remove(o)
        if lod:
            for o in objs.values():
                o.hide_render = True
            lod[0].hide_render = False
            lib.setup(res)
            small = lib.shoot(out / "tmp.png", yaw=28, res=res, dist=13.0, target=(0, 1.75, 0))
            img.alpha_composite(small.resize((res * 2 // 3, res * 2 // 3)), (W - res * 2 // 3, 20))
            lib.label(img, f"lontano ({lod[1]} tri)", (W - res // 3, 8), res // 18)
            for o in objs.values():
                o.hide_render = False
            lod[0].hide_render = True
        page.paste(img.convert("RGB"), (0, rows * res))
    page.save(out / "foglio.png")


def gif(out, rig, objs):
    lib.setup(480, 5)
    frames = []
    titles = {"idle": "FERMO", "passo": "PASSO", "volo": "VOLO", "felice": "FELICE!"}
    for name, n in rig.anims.items():
        cache = {}
        for f in range(0, n * (2 if n <= 30 else 1), 2):
            k = f % n
            if k not in cache:
                mats = rig.at(name, k)
                place(rig, objs, mats)
                layer = lib.shoot(out / "tmp.png", yaw=24, pitch=9, res=480, dist=14.3, target=(0, 2.4, 0))
                gx, gy = lib.screen((0, 0, 0))
                shrink = 1 / (1 + max(0.0, mats["corpo"][1, 3]) * 0.6)
                img = lib.backdrop((480, 480), top=(0, 150, 190), bottom=(255, 214, 92), ground=(gx, gy, 125 * shrink, 27 * shrink))
                img.alpha_composite(layer)
                lib.label(img, titles[name], (240, 8), 30)
                cache[k] = img.convert("RGB")
            frames.append(cache[k])
    pal = Image.new("RGB", (480 * 4, 480))
    for i, k in enumerate((0, len(frames) // 3, len(frames) // 2, len(frames) - 10)):
        pal.paste(frames[k], (i * 480, 0))
    pal = pal.quantize(255, method=Image.Quantize.MEDIANCUT)
    q = [f.quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
    q[0].save(out / "animazioni.gif", save_all=True, append_images=q[1:], duration=[70 if i % 3 == 0 else 60 for i in range(len(q))], loop=0, optimize=True)


def write(out, rig, pieces, objs, stats, lod, lo, hi, tri):
    r = lambda a: [round(float(x), 3) for x in a]
    info = {
        "pet": NAME,
        "ossatura": rig.kind,
        "pezzi": {n: {"perno": r(pieces[n]["pivot"]), "centro": r((s[2] + s[3]) / 2), "misure": r(s[3] - s[2]), "tri": s[0], "neon": bool(pieces[n].get("neon"))} for n, s in stats.items()},
        "far": {"centro": r((lod[2] + lod[3]) / 2), "misure": r(lod[3] - lod[2]), "tri": lod[1]},
        "ingombro": {"min": r(lo), "max": r(hi)},
        "tri": tri,
        "animazioni": list(rig.anims),
    }
    (out / "info.json").write_text(json.dumps(info, indent=1))
    rigs.export_json(rig, out / f"{NAME}_anim.json")
    place(rig, objs, rig.matrices({}))
    lib.export_glb(objs, out / f"{NAME}.glb", out / "atlas.png")
    lib.export_glb({"far": lod[0]}, out / f"{NAME}_far.glb", out / "atlas.png")


def quiet():
    """Blender scrive centinaia di righe: restano solo le nostre."""
    sys.stdout, sys.stderr = (os.fdopen(os.dup(n), "w", buffering=1) for n in (1, 2))
    null = os.open(os.devnull, os.O_WRONLY)
    os.dup2(null, 1)
    os.dup2(null, 2)


def main():
    t0 = time.time()
    quiet()
    stage = sys.argv[2] if len(sys.argv) > 2 else "forma"
    assert stage in ("forma", "foglio", "tutto", "gif"), __doc__
    out = Path(os.environ.get("PET_OUT", "/tmp/claude-0/s/345570782772/scratchpad/pet/out")).resolve() / NAME
    out.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if stage == "forma":
        lib.draft()
    pet = importlib.import_module(NAME)
    pieces = pet.pezzi()
    lid = pieces.get("palpebre", {}).get("hide", (0, 0, 0))
    rig = rigs.Rig(pet.OSSATURA, pieces, lid, getattr(pet, "MOSSE", None))
    objs, stats, lod = lib.build(pieces, out, far=stage in ("foglio", "tutto"))
    if lod:
        lod[0].hide_render = True
    lib.report(stats)
    print(f"costruzione {time.time() - t0:.0f}s", flush=True)
    errors, tri, lo, hi = check(rig, pieces, objs, stats, lod)
    if stage == "gif":
        gif(out, rig, objs)
    else:
        sheet(out, rig, objs, lod, {"forma": 320, "foglio": 384, "tutto": 384}[stage], stage != "forma")
    (out / "tmp.png").unlink(missing_ok=True)
    if stage == "tutto" and not errors:
        write(out, rig, pieces, objs, stats, lod, lo, hi, tri)
    print(f"{out} ({time.time() - t0:.0f}s)")
    if errors:
        sys.exit("ERRORI:\n- " + "\n- ".join(errors))
    print("controlli: tutto a posto")


NAME = sys.argv[1] if len(sys.argv) > 1 else sys.exit(__doc__)
main()
