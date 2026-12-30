#!/usr/bin/env python
"""Foglio di controllo out/foglio.jpg: l'insieme montato su un avatar neutro. E' un disegno di Blender, non il motore:
nastri, scintille e impronte sono un'indicazione di quello che fa il gioco."""

import math
import tempfile

import bpy
import numpy as np
from PIL import Image, ImageDraw, ImageFont

from motore import OUT, pets, rot

B = lambda p: np.stack((p[:, 0], -p[:, 2], p[:, 1]), 1)
MESHES, PNG = pets.read_glb(OUT / "owner.glb")


def material(alpha=1.0, color=None, image=None):
    """Senza luci (la texture e' gia' cotta), retro invisibile come in Roblox."""
    m = bpy.data.materials.new("m")
    m.use_nodes = True
    t = m.node_tree
    t.nodes.clear()
    N, L = t.nodes.new, t.links.new
    out, mix, geo = N("ShaderNodeOutputMaterial"), N("ShaderNodeMixShader"), N("ShaderNodeNewGeometry")
    tr, em = N("ShaderNodeBsdfTransparent"), N("ShaderNodeEmission")
    if image:
        tex = N("ShaderNodeTexImage")
        tex.image = image
        L(tex.outputs["Color"], em.inputs[0])
    else:
        em.inputs[0].default_value = (*[(int(color[i : i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)], 1)
    if alpha < 1:
        half = N("ShaderNodeMixShader")
        half.inputs[0].default_value = alpha
        L(tr.outputs[0], half.inputs[1])
        L(em.outputs[0], half.inputs[2])
        front = half
    else:
        front = em
    L(geo.outputs["Backfacing"], mix.inputs[0])
    L(front.outputs[0], mix.inputs[1])
    L(tr.outputs[0], mix.inputs[2])
    L(mix.outputs[0], out.inputs[0])
    return m


def obj(verts, faces, mat, uv=None):
    me = bpy.data.meshes.new("m")
    me.from_pydata(B(np.asarray(verts, float)).tolist(), [], faces)
    if uv is not None:
        layer = me.uv_layers.new(name="uv")
        for d, i in zip(layer.uv, np.asarray(faces).ravel()):
            d.vector = (uv[i, 0], 1 - uv[i, 1])
    me.materials.append(mat)
    ob = bpy.data.objects.new("o", me)
    bpy.context.collection.objects.link(ob)
    return ob


def add(name, mat, at=(0, 0, 0), r=None, scale=1):
    pos, _, uv, index = MESHES[f"ownerfx_{name}"]
    pos = pos * scale
    obj((pos @ r.T if r is not None else pos) + at, index.reshape(-1, 3).tolist(), mat, uv)


def box(at, size, r=None, pivot=None, color=(0.42, 0.45, 0.55)):
    s = np.array(size) / 2
    v = np.array([(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]) * s + at
    if r is not None:
        v = (v - pivot) @ r.T + pivot
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    m = bpy.data.materials.new("a")
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*color, 1)
    me = bpy.data.meshes.new("b")
    me.from_pydata(B(v).tolist(), [], f)
    me.materials.append(m)
    ob = bpy.data.objects.new("b", me)
    bpy.context.collection.objects.link(ob)
    mod = ob.modifiers.new("s", "BEVEL")
    mod.width = 0.12


def avatar(pose):
    """R15 neutro, piedi a y=0, guarda verso -Z."""
    stride = {"idle": 0, "run": 38, "jump": 18}[pose]
    for s in (1, -1):
        box((s * 0.5, 1, 0), (0.95, 2, 0.95), rot("x", s * stride), np.array((0, 2, 0)), (0.12, 0.14, 0.24))
        arm = -s * stride if pose == "run" else (-150 if pose == "jump" else 0)
        box((s * 1.5, 3, 0), (0.9, 2, 0.9), rot("x", arm * 0.8), np.array((0, 3.8, 0)))
    box((0, 3, 0), (2, 2, 1), color=(0.23, 0.27, 0.42))
    box((0, 4.62, 0), (1.2, 1.2, 1.2), color=(0.8, 0.55, 0.35))
    for s in (1, -1):
        box((s * 0.24, 4.75, -0.61), (0.14, 0.24, 0.04), color=(0.01, 0.01, 0.02))
    box((0, 4.34, -0.61), (0.5, 0.08, 0.04), color=(0.01, 0.01, 0.02))


POSES = {  # apertura all'indietro, alzata, ventaglio, scala
    "idle": (24, 2, 0, 1.0),
    "run": (42, 12, 5, 1.04),
    "jump": (8, 20, 11, 1.12),
    "mine": (50, -14, -4, 0.85),  # come la vede l'Owner: piu' bassa e chiusa
}


def wings(mat, pose):
    sweep, roll, fan, scale = POSES[pose]
    for side in (1, -1):
        base = rot("y", -side * sweep) @ rot("z", side * roll)
        flip = np.eye(3) if side == 1 else rot("y", 180)
        at = np.array((side * 0.42, 3.45, 0.78))
        add("gear", mat, at, base @ flip @ rot("z", 11), scale)
        add("bone", mat, at, base @ flip, scale)
        add("low", mat, at, base @ rot("z", -side * fan) @ flip, scale)
        add("high", mat, at, base @ rot("z", side * fan * 0.6) @ flip, scale)


def halo(mat, drop=0.0):
    at = np.array((0, 6.75 - drop, 0.15))
    add("halo", mat, at)
    add("ring", mat, at, rot("y", 24) @ rot("x", 52))
    add("hand_a", mat, at, rot("z", -52))
    add("hand_b", mat, at, rot("z", 70))
    add("core", mat, at + (0, 0, 0.02), None, 0.9)


def ground(mat, chime=False):
    add("dial_out", mat, (0, 0.04, 0))
    add("dial_in", mat, (0, 0.08, 0), rot("y", 17))
    add("dial_gears", mat, (0, 0.06, 0), rot("y", 8))
    add("dial_hands", mat, (0, 0.1, 0), rot("y", 90 if chime else -28))


def orbit(mat, far=1.0):
    for i, n in enumerate(("crystal", "cog", "glass", "coin")):
        a = math.radians(i * 90 + 50)
        r = 3.1 * far
        add(n, mat, (r * math.sin(a), 2.3 + 0.75 * math.sin(a + 0.6), r * math.cos(a)), rot("y", i * 40) @ rot("z", 14), 1.05)


def star(at, r, color):
    a = np.arange(8) * math.pi / 4
    rr = np.where(np.arange(8) % 2 == 0, r, r * 0.22)
    v = np.column_stack((rr * np.cos(a), rr * np.sin(a), np.zeros(8))) + at
    m = material(1, color)
    obj(v, [tuple(range(8))[::-1]], m)
    obj(v + (0, 0, 0.001), [tuple(range(8))], m)


def ribbon(path, width, color, alpha=0.62):
    """Nastro che si assottiglia e svanisce, fatto a gradini."""
    path = np.array(path, float)
    t = np.linspace(0, 1, 22)
    k = np.linspace(0, 1, len(path))
    p = np.column_stack([np.interp(t, k, path[:, i]) for i in range(3)])
    for i in range(len(t) - 1):
        w0, w1 = width * (1 - t[i] * 0.85), width * (1 - t[i + 1] * 0.85)
        v = [p[i] + (0, w0 / 2, 0), p[i] - (0, w0 / 2, 0), p[i + 1] - (0, w1 / 2, 0), p[i + 1] + (0, w1 / 2, 0)]
        m = material(alpha * (1 - t[i]) ** 0.8, color)
        obj(v, [(0, 1, 2, 3)], m)
        obj(np.array(v) + (0.002, 0, 0), [(3, 2, 1, 0)], m)


def scene(kind):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    path = tempfile.mktemp(suffix=".png")
    open(path, "wb").write(PNG)
    image = bpy.data.images.load(path)
    mat = material(image=image)
    pose = {"run": "run", "jump": "jump", "mine": "run"}.get(kind, "idle")
    avatar(pose)
    halo(mat, 0.0)
    wings(material(0.45, image=image) if kind == "mine" else mat, "mine" if kind == "mine" else pose)
    ground(mat, kind == "chime")
    orbit(mat, 1.55 if kind == "chime" else 1.0)
    if kind == "chime":
        add("wave", mat, (0, 0.3, 0), None, 8.4)
        a = np.linspace(0, 2 * math.pi, 49)
        for inner, outer, alpha in ((6.6, 8.4, 0.3), (7.6, 8.4, 0.35), (8.4, 9.0, 0.2)):  # alone dell'onda
            m = material(alpha, "FFF2A0")
            for i in range(48):
                v = [(r * math.sin(x), 0.25 + alpha * 0.1, r * math.cos(x)) for r, x in ((inner, a[i]), (outer, a[i]), (outer, a[i + 1]), (inner, a[i + 1]))]
                obj(v, [(0, 1, 2, 3)], m)
        for i in range(36):
            x = i * math.pi / 18
            star((8.4 * math.sin(x), 0.7 + (i % 3) * 0.5, 8.4 * math.cos(x)), 0.3 + 0.12 * (i % 2), ("FFE45A", "7CFFF4", "FF6AE0")[i % 3])
    rng = np.random.default_rng(5)
    for i in range(34):
        a, r = rng.uniform(0, 6.3), rng.uniform(2.0, 5.2)
        star((r * math.sin(a), rng.uniform(0.3, 7.5), r * math.cos(a)), rng.uniform(0.08, 0.24), ("FFE45A", "7CFFF4", "FF6AE0")[i % 3])
    if kind in ("run", "mine"):
        dim = 0.6 if kind == "mine" else 1
        sweep, roll, _, scale = POSES["mine" if kind == "mine" else "run"]
        for side, color in ((1, "FFD21F"), (-1, "B455FF")):  # dalle punte delle ali
            tip = rot("y", -side * sweep) @ rot("z", side * roll) @ np.array((side * 5.0, 3.6, 0)) * scale + (side * 0.42, 3.45, 0.78)
            ribbon([tip, tip + (0, -0.5, 2.5), tip + (-side * 0.3, -1.1, 6), tip + (-side * 0.6, -1.5, 10)], 1.7 * dim, color, 0.85 * dim)
        ribbon([(0, 2.7, 0.8), (0, 2.2, 4), (0, 2.0, 8), (0, 1.9, 12)], 0.9 * dim, "3DF0FF", 0.7 * dim)
        for i in range(5):
            add("step", material(1 - i * 0.17, image=image), ((-1) ** i * 0.55, 0.15, 1.8 + i * 1.9), rot("y", i * 33), 1.0)


def shoot(width, height, span, look, up, turn):
    s = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    cam.type, cam.ortho_scale = "ORTHO", span
    ob = bpy.data.objects.new("c", cam)
    s.collection.objects.link(ob)
    a, e = math.radians(turn), math.radians(up)
    d = np.array((math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e))) * 60 + look
    ob.location = (d[0], -d[2], d[1])
    ob.rotation_euler = (math.pi / 2 - e, 0, a)
    sun = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    sun.data.energy = 3.2
    sun.rotation_euler = (math.radians(50), 0, a + 0.6)
    s.collection.objects.link(sun)
    s.world = bpy.data.worlds.new("w")
    s.world.use_nodes = True
    s.world.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.6, 0.75, 1)
    s.camera = ob
    s.render.engine, s.cycles.samples = "CYCLES", 12
    s.cycles.use_denoising = False
    s.cycles.transparent_max_bounces = 64
    s.render.film_transparent = True
    s.view_settings.view_transform = "Standard"
    s.render.threads_mode, s.render.threads = "FIXED", 2
    s.render.resolution_x, s.render.resolution_y = width, height
    out = tempfile.mktemp(suffix=".png")
    s.render.filepath = out
    bpy.ops.render.render(write_still=True)
    return Image.open(out).convert("RGBA")


W, H = 760, 660


def card(view, label):
    g = np.linspace(0, 1, view.height)[:, None, None]
    bg = np.array((92, 150, 235)) * (1 - g) + np.array((64, 52, 128)) * g
    base = Image.fromarray(np.broadcast_to(bg, (view.height, view.width, 3)).astype(np.uint8)).convert("RGBA")
    base.alpha_composite(view)
    ImageDraw.Draw(base).text((14, 10), label, fill="white", font=ImageFont.load_default(26), stroke_width=3, stroke_fill=(30, 14, 50))
    return base


VIEWS = [  # scena, etichetta, ampiezza, punto, alzo, giro (0 = da dietro)
    ("idle", "davanti, fermo", 13.6, (0, 4.1, 0), 12, 180),
    ("idle", "dietro, fermo", 13.6, (0, 4.1, 0), 12, 0),
    ("idle", "tre quarti, fermo", 13.6, (0, 4.1, 0), 18, 38),
    ("run", "in corsa (di fianco)", 18, (0, 3.8, 3.5), 14, 68),
    ("jump", "salto: ali spalancate", 14.6, (0, 4.5, 0), 8, 22),
    ("chime", "rintocco (ogni 12 s)", 21.5, (0, 3, 0), 36, 30),
    ("mine", "come si vede l'Owner", 15, (0, 4.6, 0), 22, 0),
    ("idle", "da lontano (sagoma)", 40, (0, 6, 0), 10, 16),
]
PIECES = ["halo", "ring", "hand_a", "hand_b", "core", "gear", "bone", "low", "high", "crystal", "cog", "glass", "coin", "step", "dial_out", "dial_in", "dial_gears", "dial_hands"]

if __name__ == "__main__":
    sheet = Image.new("RGBA", (W * 3, H * 3 + 3 * 250), (48, 36, 96, 255))
    for i, (kind, label, span, look, up, turn) in enumerate(VIEWS):
        scene(kind)
        view = shoot(W, H, span, look, up, turn)
        if label.startswith("da lontano"):
            view = view.resize((W // 3, H // 3), Image.LANCZOS).resize((W, H), Image.NEAREST)
        sheet.alpha_composite(card(view, label), ((i % 3) * W, (i // 3) * H))
    # i pezzi singoli, nell'ultima casella e nella fascia sotto
    cw, ch = W * 3 // 9, 250
    for i, n in enumerate(PIECES):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        path = tempfile.mktemp(suffix=".png")
        open(path, "wb").write(PNG)
        pos = MESHES[f"ownerfx_{n}"][0]
        lo, hi = pos.min(0), pos.max(0)
        add(n, material(image=bpy.data.images.load(path)))
        flat = n.startswith("dial") or n == "step"
        span = float(max(hi - lo)) * 1.15
        view = shoot(cw, ch, span, (lo + hi) / 2, 75 if flat else 10, 0 if flat else 14)
        sheet.alpha_composite(card(view, n), ((i % 9) * cw, H * 3 + (i // 9) * ch))
    sheet = sheet.crop((0, 0, W * 3, H * 3 + 2 * ch))
    d = ImageDraw.Draw(sheet)
    d.text((W * 2 + 30, H * 2 + 40), "IL SIGNORE DEL TEMPO\nanteprima Blender, non il motore\n\n"
           f"{sum(len(m[3]) // 3 for m in MESHES.values())} triangoli, 1 texture 1024\nsotto: i pezzi singoli",
           fill="white", font=ImageFont.load_default(30))
    sheet.convert("RGB").save(OUT / "foglio.jpg", quality=90)
    print(OUT / "foglio.jpg")
