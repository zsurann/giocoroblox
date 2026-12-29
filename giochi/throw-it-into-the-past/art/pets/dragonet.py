"""PEBBLE, il draghetto (pal_dragonet): solo cio' che e' suo.

Uso: python art/pets/dragonet.py <cartella di uscita> [viste|foto|gif|tutto] [old.glb]      (bpy 5.x, numpy, Pillow)
"""

import sys
import time
from pathlib import Path

import bpy
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from lib import *  # noqa: E402,F403

OUT = Path(sys.argv[1]).resolve()
STAGE = sys.argv[2] if len(sys.argv) > 2 else "viste"
OUT.mkdir(parents=True, exist_ok=True)

SKIN, SKIN_D = rgb("8A72F2"), rgb("5A43C9")
BELLY, BELLY_D = rgb("FFF1C4"), rgb("F2B866")
WING, WING_L = rgb("E0136F"), rgb("FF5AA6")
GOLD, GOLD_D = rgb("FFC31F"), rgb("F07A0C")
IVORY, PINK = rgb("FFF6E0"), rgb("FF5C9E")


def flat(c):
    return lambda P, N: np.tile(c, (len(P), 1))


def skin(P, N):
    col = flat(SKIN)(P, N)
    return mix(col, SKIN_D, np.clip((-P[:, 2] - 0.2) / 1.4, 0, 1) * 0.55)  # schiena piu' scura


def gold(y0, y1):
    return lambda P, N: mix(GOLD_D, GOLD * 1.0 + 0.0, (P[:, 1] - y0) / (y1 - y0))


# ---------- testa ----------
skull = ell((0, 2.02, 0.1), (1.12, 0.94, 0.94))
for d in (-1, 1):
    skull = skull.add(ell((d * 0.58, 1.66, 0.4), (0.52, 0.35, 0.46)), 0.22)
head_shape = skull.add(ell((0, 1.63, 0.9), (0.52, 0.31, 0.43)), 0.17)


def front_z(x, y):
    return ray(head_shape, (x, y, 0.1), (0, 0, 1))[2]


def head_paint(P, N):
    col = skin(P, N)
    front = P[:, 2] > 0.55
    x, y = P[:, 0], P[:, 1]
    # muso piu' chiaro, sotto
    m = np.hypot(x / 0.5, (y - 1.56) / 0.27)
    col = mix(col, rgb("BFAEFF"), soft(1.0, m, 0.5) * front)
    for d in (-1, 1):
        cheek = np.hypot((x - d * 0.76) / 0.25, (y - 1.7) / 0.15)
        col = mix(col, PINK, np.clip(1.25 - cheek, 0, 1) ** 0.6 * 0.95 * (P[:, 2] > 0.2))
        for k in (-1, 1):  # due trattini di luce sulle guance
            streak = np.hypot((x - d * 0.76 - k * 0.07 - (y - 1.72) * 0.5) / 0.022, (y - 1.72) / 0.055)
            col = mix(col, rgb("FFD3E6"), soft(1.0, streak, 0.4) * (P[:, 2] > 0.2))
        nose = np.hypot((x - d * 0.15) / 0.055, (y - 1.755 - d * (x - d * 0.15) * 0.25) / 0.042)
        col = mix(col, INK, soft(1.0, nose, 0.3) * front)
        brow = np.abs(np.hypot(x - d * 0.54, y - 2.24) - 0.48)
        col = mix(col, rgb("B9A8FF"), soft(0.025, brow, 0.02) * soft(0.2, np.abs(x - d * 0.55), 0.1) * (y > 2.46) * front)
    # bocca: sorriso a "w" aperto, con linguetta e un dentino
    top = 1.555 - 0.05 * np.sin(np.clip(np.abs(x) / 0.27, 0, 1) * np.pi) + 0.02 * (np.abs(x) / 0.27) ** 2
    open_ = 1.555 - 0.19 * np.sqrt(np.clip(1 - (x / 0.19) ** 2, 0, 1))
    mouth = (np.abs(x) < 0.19) & (y < top) & (y > open_) & front
    col[mouth] = rgb("7A1650")
    tongue = mouth & (np.hypot(x / 0.13, (y - 1.375) / 0.085) < 1)
    col[tongue] = rgb("FF6C97")
    edge = np.minimum(np.abs(y - top) + np.maximum(np.abs(x) - 0.27, 0), np.where(np.abs(x) < 0.19, np.abs(y - open_), 1))
    col = mix(col, INK, soft(0.022, edge, 0.012) * front)
    fang = (x > 0.075) & (x < 0.15) & (y < top - 0.012) & (y > top - 0.085 + np.abs(x - 0.112) * 1.9) & front
    col[fang] = IVORY
    # tre scagliette sulla fronte
    for sx, sy, r in ((-0.2, 2.62, 0.075), (0.02, 2.72, 0.095), (0.23, 2.62, 0.065)):
        col = mix(col, SKIN_D, soft(1.0, np.hypot((x - sx) / r, (y - sy) / (r * 0.8)), 0.35) * front * 0.8)
    return col


EYE = (0.36, 0.43, 0.17)


def eye_frame(d):
    x, y = d * 0.52, 2.15
    surf = V(x, y, front_z(x, y))
    n = normals(head_shape, surf[None])[0] * 0.55 + V(0, 0, 0.45)
    A = frame(n)
    return surf - A[2] * 0.035, A


def eye_paint(c, A, d):
    def paint(P, N):
        q = (P - c) @ A.T
        a, b = q[:, 0] / EYE[0], q[:, 1] / EYE[1]
        r = np.hypot(a, b)
        col = np.tile(rgb("FFFFFF"), (len(P), 1))
        col = mix(col, rgb("C9C2F2"), (b - 0.2) / 0.8)
        ia, ib = a + d * 0.07, b + 0.02
        iris = np.hypot(ia / 0.83, ib / 0.84)
        grad = mix(rgb("120A2E"), rgb("3B1C8C"), (0.3 - ib) / 0.8)
        grad = mix(grad, rgb("A24BFF"), (-ib - 0.2) / 0.55)
        grad = mix(grad, rgb("FF9BE8"), soft(0.17, np.hypot(ia / 2.6, (ib + 0.66) / 0.9), 0.14))
        col = mix(col, grad, soft(1.0, iris, 0.035))
        col = mix(col, rgb("08041A"), soft(1.0, np.hypot(ia / 0.44, (ib - 0.06) / 0.5), 0.07))
        for ha, hb, hr in ((-0.27, 0.37, 0.27), (0.3, -0.34, 0.13), (-0.42, -0.02, 0.065)):
            col = mix(col, rgb("FFFFFF"), soft(1.0, np.hypot((a - ha) / hr, (b - hb) / (hr * 0.95)), 0.09))
        col = mix(col, INK, soft(-0.92, -r - 0.05 * np.clip(b, 0, 1), 0.035))  # orlo, piu' spesso sopra
        return col

    return paint


def lid_paint(c, A, d):
    def paint(P, N):
        q = (P - c) @ A.T
        a, b = q[:, 0] / EYE[0], q[:, 1] / EYE[1]
        col = skin(P, N)
        arc = np.abs(b - (0.02 - 0.55 * a * a))  # occhio felice ^
        col = mix(col, INK, soft(0.1, arc, 0.04) * soft(0.78, np.abs(a), 0.06) * (q[:, 2] > 0))
        return col

    return paint


head_blobs = [Blob(head_shape, head_paint, 1150, uv=1.4, front=True)]
lid_blobs = []
for d in (-1, 1):
    c, A = eye_frame(d)
    seen = lambda P, c=c, A=A: (P - c) @ A[2] > 0.0
    head_blobs.append(Blob(ell(c, EYE, A), eye_paint(c, A, d), 300, line=0, uv=2.4, h=0.022, ao=False, shade=False, keep=seen))
    lid_blobs.append(Blob(ell(c, (EYE[0] + 0.035, EYE[1] + 0.035, EYE[2] + 0.04), A), lid_paint(c, A, d), 150, line=0, h=0.025, ao=False, keep=seen))
    # corna ad anelli
    horn = curve((d * 0.52, 2.72, -0.05), (d * 0.9, 3.06, -0.12), (d * 0.9, 3.3, -0.55), 7)
    head_blobs.append(
        Blob(
            chain(horn, np.linspace(0.2, 0.035, 7)),
            lambda P, N: mix(IVORY, rgb("F2A65A"), soft(0.02, np.abs((P[:, 1] * 7.5 - P[:, 2] * 3) % 1 - 0.5), 0.14) * (P[:, 1] < 3.22)),
            84,
            line=0.034,
            h=0.022,
        )
    )
    # orecchie a pinna
    A2 = frame((d * -0.35, 0, 1))
    A2 = A2 if d > 0 else A2 * np.array((-1, 1, 1))[:, None]
    o = V(d * 1.0, 1.98, -0.08)
    fin = [(0, 0.2), (0.28, 0.31), (0.56, 0.36), (0.45, 0.06), (0.26, -0.15), (0, -0.2)]
    ear = plate(o, A2, fin, 0.13, 0.05)

    def paint_ear(P, N, o=o, A2=A2):
        q = (P - o) @ A2.T
        inner = np.hypot((q[:, 0] - 0.27 - q[:, 1] * 0.5) / 0.2, (q[:, 1] - 0.1 - (q[:, 0] - 0.27) * 0.35) / 0.11)
        return mix(skin(P, N), PINK, soft(1.0, inner, 0.25) * (q[:, 2] > 0))

    head_blobs.append(Blob(ear, paint_ear, 76, line=0.034, h=0.022))
# cresta dorata
for y, z, tall, r in ((2.86, 0.34, 0.36, 0.16), (2.9, -0.1, 0.34, 0.17), (2.73, -0.5, 0.28, 0.15)):
    spike = curve((0, y - 0.1, z), (0, y + tall * 0.7, z), (0, y + tall, z - 0.2), 5)
    head_blobs.append(Blob(chain(spike, np.linspace(r, 0.035, 5)), gold(y, y + tall), 56, line=0.032, h=0.022))

for d in (-1, 1):  # due punte piccole accanto alla prima: la cresta si legge anche di fronte
    a = V(d * 0.21, 2.76, 0.42)
    head_blobs.append(Blob(chain([a, a + V(d * 0.07, 0.29, -0.02)], [0.095, 0.025]), gold(2.8, 3.1), 30, line=0.028, h=0.018))


# ---------- corpo ----------
body_shape = ell((0, 0.68, -0.1), (0.72, 0.58, 0.64)).add(ell((0, 1.12, -0.02), (0.5, 0.46, 0.46)), 0.3)


def body_paint(P, N):
    col = skin(P, N)
    x, y = P[:, 0], P[:, 1]
    front = P[:, 2] > 0.0
    belly = np.hypot(x / (0.5 - 0.1 * np.clip((y - 0.7) / 0.6, 0, 1)), (y - 0.74) / 0.62)
    col = mix(col, SKIN_D, soft(1.1, belly, 0.05) * front * 0.55)
    cream = mix(BELLY, BELLY_D, (0.75 - y) / 0.6)
    stripe = soft(0.02, np.abs(((y + x * x * 0.55) / 0.19) % 1 - 0.5) * 0.19, 0.015)
    cream = mix(cream, BELLY_D, stripe * 0.85)
    return np.where(((belly < 1.0) & front)[:, None], cream, col)


body_blobs = [Blob(body_shape, body_paint, 420, uv=1.2)]
for d in (-1, 1):
    arm = chain([(d * 0.47, 1.06, 0.18), (d * 0.53, 0.78, 0.47), (d * 0.36, 0.66, 0.66)], [0.17, 0.155, 0.17])
    body_blobs.append(Blob(arm, skin, 96, line=0.033, h=0.022))
    for k in (-1, 0, 1):
        base = V(d * 0.36 + k * 0.085, 0.64, 0.8 - 0.02 * abs(k))
        body_blobs.append(Blob(chain([base, base + V(0, -0.05, 0.075)], [0.045, 0.012]), flat(IVORY), 14, line=0, h=0.012, ao=False))
for y, z in ((1.22, -0.5), (0.86, -0.7)):
    spike = curve((0, y, z + 0.08), (0, y + 0.1, z - 0.14), (0, y + 0.22, z - 0.2), 4)
    body_blobs.append(Blob(chain(spike, np.linspace(0.14, 0.035, 4)), gold(y, y + 0.22), 44, line=0.03, h=0.022))


# ---------- zampe ----------
def foot(d):
    x = d * 0.6
    s = ell((x, 0.23, 0.22), (0.35, 0.25, 0.46)).add(ell((d * 0.62, 0.46, -0.1), (0.33, 0.36, 0.4)), 0.14)
    for k in (-1, 0, 1):
        s = s.add(ell((x + k * 0.19, 0.14, 0.62 - 0.04 * abs(k)), (0.12, 0.13, 0.13)), 0.035)

    def paint(P, N):
        col = skin(P, N)
        pad = np.hypot((P[:, 0] - x) / 0.14, (P[:, 2] - 0.3) / 0.2)
        return mix(col, PINK, soft(1.0, pad, 0.2) * (P[:, 1] < 0.04))

    blobs = [Blob(s.floor(0.0), paint, 270, h=0.024)]
    for k in (-1, 0, 1):
        base = V(x + k * 0.19, 0.13, 0.72 - 0.04 * abs(k))
        blobs.append(Blob(chain([base, base + V(0, -0.055, 0.11)], [0.06, 0.012]).floor(0), flat(IVORY), 18, line=0, h=0.012, ao=False))
    return blobs


# ---------- coda ----------
path = np.concatenate(
    (curve((0, 0.6, -0.45), (-0.2, 0.0, -1.6), (-1.15, 0.34, -1.25), 8), curve((-1.15, 0.34, -1.25), (-1.95, 0.62, -0.9), (-1.72, 1.12, -0.5), 8)[1:])
)


def tail_paint(P, N):
    col = skin(P, N)
    return mix(col, rgb("BFAEFF"), np.clip(-N[:, 1] * 1.5, 0, 1))


tail_blobs = [Blob(chain(path, np.linspace(0.34, 0.085, len(path))), tail_paint, 300)]
spade = [(0, 0.04), (0.38, -0.12), (0.24, 0.24), (0, 0.72), (-0.24, 0.24), (-0.38, -0.12)]
A3 = frame((-0.15, -0.1, 1), up=(-0.4, 1, 0.1))
tail_blobs.append(Blob(plate((-1.72, 1.08, -0.5), A3, spade, 0.15, 0.045), gold(1.1, 1.7), 140, line=0.034, h=0.018))
for i, r in ((4, 0.11), (8, 0.095), (11, 0.075)):
    p = path[i]
    lift = 0.34 - 0.255 * i / (len(path) - 1)
    a = p + V(0, lift - 0.05, 0)
    tail_blobs.append(Blob(chain([a, a + V(-0.04, 0.17, -0.07)], [r, 0.025]), gold(a[1], a[1] + 0.15), 40, line=0.028, h=0.02))


# ---------- ali ----------
def wing(d):
    o = V(d * 0.42, 1.28, -0.5)
    u, v = V(d * np.cos(0.34), 0, -np.sin(0.34)), V(0, 1, 0)
    A = np.array((u, v, np.cross(u, v)))
    P2 = lambda x, y: o + u * x + v * y
    outline = [(0, 0.06), (0.3, 0.86), (0.92, 1.5), (1.74, 1.6), (1.48, 1.08), (1.68, 0.46), (1.2, 0.52), (1.04, -0.04), (0.68, 0.14), (0.32, -0.28), (0, -0.16)]

    def paint(P, N):
        q = (P - o) @ A.T
        col = mix(WING, WING_L, (np.hypot(q[:, 0], q[:, 1]) - 0.45) / 1.0)
        for tip in ((1.68, 0.46), (1.04, -0.04)):  # nervature
            a, b = np.array((0.55, 0.85)), np.array(tip)
            t = np.clip((q[:, :2] - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
            dist = np.linalg.norm(q[:, :2] - a - t[:, None] * (b - a), axis=1)
            col = mix(col, rgb("A8105F"), soft(0.09, dist, 0.08) * 0.8)
        return col

    bone = chain([P2(0, 0), P2(0.28, 0.88), P2(0.9, 1.5), P2(1.74, 1.61)], [0.15, 0.12, 0.085, 0.04])
    claw = curve(P2(0.9, 1.56), P2(0.92, 1.8), P2(1.06, 1.86), 4)
    return [
        Blob(plate(o, A, outline, 0.085, 0.03), paint, 180, line=0.033, h=0.022, uv=0.9),
        Blob(bone, skin, 100, line=0.033, h=0.022),
        Blob(chain(claw, [0.075, 0.055, 0.035, 0.015]), flat(IVORY), 28, line=0.022, h=0.015),
    ]


LID = (0, 0, 0.46)
PIECES = {
    "corpo": {"pivot": (0, 0.55, -0.05), "blobs": body_blobs},
    "testa": {"pivot": (0, 1.3, 0.05), "parent": "corpo", "blobs": head_blobs},
    "palpebre": {"pivot": (0, 2.1, 0.8), "parent": "testa", "blobs": lid_blobs, "hide": (0, 0, -LID[2])},
    "alaS": {"pivot": (-0.45, 1.3, -0.5), "parent": "corpo", "blobs": wing(-1)},
    "alaD": {"pivot": (0.45, 1.3, -0.5), "parent": "corpo", "blobs": wing(1)},
    "coda": {"pivot": (0, 0.6, -0.55), "parent": "corpo", "blobs": tail_blobs},
    "zampaS": {"pivot": (-0.56, 0.45, -0.05), "blobs": foot(-1)},
    "zampaD": {"pivot": (0.56, 0.45, -0.05), "blobs": foot(1)},
}
RIG = Rig(PIECES, LID)


# ---------- uscite ----------
def views(objs):
    """Foglio di controllo: davanti, tre quarti, lato, dietro, muso."""
    setup(512, 8)
    cells = []
    for name, yaw, extra in (("davanti", 0, {}), ("tre quarti", 32, {}), ("lato", 90, {}), ("dietro", 180, {}), ("muso", 12, {"target": (0, 1.9, 0.5), "dist": 6.6}), ("occhi chiusi", 0, {"lids": 1})):
        lids = extra.pop("lids", 0)
        RIG.apply(objs, RIG.matrices({"palpebre": (RIG.blink(lids), (0, 0, 0))}))
        img = backdrop((512, 512))
        img.alpha_composite(shoot(OUT / "tmp.png", yaw=yaw, res=512, **extra))
        label(img, name, (256, 8))
        cells.append(img)
    sheet = Image.new("RGBA", (1536, 1024))
    for i, c in enumerate(cells):
        sheet.paste(c, (i % 3 * 512, i // 3 * 512))
    sheet.convert("RGB").save(OUT / "giro.png")


def old_model(glb_path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=glb_path)
    new = [o for o in bpy.data.objects if o not in before]
    for o in new:
        if o.type != "MESH":
            continue
        for slot in o.material_slots:
            c = slot.material.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value
            slot.material = toon("old", color=tuple(c))
    return new


def character():
    """Personaggio Roblox a blocchi alto 5 studs."""
    parts = []
    for size, pos, color in (
        ((0.95, 2, 1), (-0.5, 1, 0), "2E7D32"),
        ((0.95, 2, 1), (0.5, 1, 0), "2E7D32"),
        ((2, 2, 1), (0, 3, 0), "1E88E5"),
        ((0.95, 2, 1), (-1.5, 3, 0), "F5CD30"),
        ((0.95, 2, 1), (1.5, 3, 0), "F5CD30"),
        ((1.1, 1.0, 1.1), (0, 4.5, 0), "F5CD30"),
        ((0.13, 0.2, 0.02), (-0.22, 4.62, 0.56), "151515"),
        ((0.13, 0.2, 0.02), (0.22, 4.62, 0.56), "151515"),
        ((0.45, 0.08, 0.02), (0, 4.27, 0.56), "151515"),
    ):
        bpy.ops.mesh.primitive_cube_add(size=1)
        o = bpy.context.object
        o.scale = (size[0], size[2], size[1])
        o.location = B(pos)
        o.data.materials.append(toon("c", color=(*(rgb(color) ** 2.2), 1)))
        parts.append(o)
    return parts


def photos(objs, old_glb):
    setup(512, 16)
    rest = RIG.matrices({})
    RIG.apply(objs, rest)
    # Roblox: solo cio' che il motore avra'
    img = backdrop((900, 900), top=(60, 150, 255), bottom=(190, 235, 255), ground=(450, 790, 300, 55))
    img.alpha_composite(shoot(OUT / "tmp.png", yaw=28, pitch=10, res=900, dist=11.6, target=(0, 1.65, 0)))
    img.convert("RGB").save(OUT / "roblox.png")
    # primo piano
    img = backdrop((700, 700))
    img.alpha_composite(shoot(OUT / "tmp.png", yaw=14, pitch=4, res=700, dist=6.2, target=(0, 1.9, 0.5)))
    img.convert("RGB").save(OUT / "muso.png")
    # prima e dopo
    cells = []
    old = old_model(old_glb) if old_glb else []
    for name, show_old in (("PRIMA", True), ("ADESSO", False)):
        for o in old:
            o.hide_render = not show_old
        for o in objs.values():
            o.hide_render = show_old
        img = backdrop((700, 700))
        img.alpha_composite(shoot(OUT / "tmp.png", yaw=30, pitch=9, res=700, dist=12.2, target=(0, 1.65, 0)))
        label(img, name, (350, 14), 40)
        cells.append(img)
    for o in old:
        bpy.data.objects.remove(o)
    both = Image.new("RGBA", (1400, 700))
    for i, c in enumerate(cells):
        both.paste(c, (i * 700, 0))
    both.convert("RGB").save(OUT / "confronto.png")
    # taglie: 1x = 1.6 studs per unita' (BODY in ModelBuilder)
    for o in objs.values():
        o.hide_render = False
    man = character()
    sizes, gap = (1, 1.45, 1.8, 3), 1.6
    xs, x = [], 3.0
    for s in sizes:
        w = 4.2 * 1.6 * s * 0.86
        xs.append(x + w / 2)
        x += w + gap * 0.3
    total = x + 2
    mid = total / 2 - 2
    W, H = 2000, 800
    s_ = bpy.context.scene
    s_.render.resolution_x, s_.render.resolution_y = W, H
    layers = []
    cam_args = dict(yaw=0, pitch=5, target=(mid, 7.4, 0), dist=total * 85 / 36 * 1.06, lens=85)
    for i, (s, cx) in enumerate(zip(sizes, xs)):
        RIG.apply(objs, rest, scale=1.6 * s, at=(cx, 0, 0))
        for o in man:
            o.hide_render = i != 0
        layers.append(shoot(OUT / "tmp.png", **cam_args))
    s_.camera.data.clip_end = 1000
    img = backdrop((W, H), top=(90, 40, 190), bottom=(255, 150, 90))
    d = ImageDraw.Draw(img, "RGBA")
    d.rectangle((0, screen((mid, 0, 0))[1], W, H), fill=(255, 196, 60, 255))
    for cx, s in zip(xs, sizes):
        px, py = screen((cx, 0, 0))
        r = (screen((cx + 2.6 * s, 0, 0))[0] - px)
        d.ellipse((px - r, py - r * 0.16, px + r, py + r * 0.2), fill=(120, 60, 60, 70))
    for layer in layers:
        img.alpha_composite(layer)
    for cx, s in zip(xs, sizes):
        px, py = screen((cx, 0, 0))
        label(img, f"{s}x", (px, py + 36), 44)
    px, py = screen((0, 0, 0))
    label(img, "tu (5 studs)", (px, py + 40), 30)
    img.convert("RGB").save(OUT / "taglie.png")
    for o in man:
        bpy.data.objects.remove(o)


def gif(objs):
    s = setup(480, 5)
    frames = []
    titles = {"idle": "FERMO", "saltello": "SALTELLO", "volo": "VOLO", "felice": "FELICE!"}
    for name, (fn, n) in ANIMS.items():
        reps = 2 if n <= 30 else 1
        cache = {}
        for f in range(0, n * reps, 2):
            k = f % n
            if k not in cache:
                mats = RIG.matrices(fn(RIG, k, n))
                RIG.apply(objs, mats)
                up = max(0.0, mats["corpo"][1, 3])
                s.render.resolution_x = s.render.resolution_y = 480
                layer = shoot(OUT / "tmp.png", yaw=24, pitch=9, res=480, dist=14.3, target=(0, 2.4, 0))
                gx, gy = screen((0, 0, 0))
                shrink = 1 / (1 + up * 0.6)
                img = backdrop((480, 480), top=(0, 150, 190), bottom=(255, 214, 92), ground=(gx, gy, 125 * shrink, 27 * shrink))
                img.alpha_composite(layer)
                label(img, titles[name], (240, 8), 30)
                cache[k] = img.convert("RGB")
            frames.append(cache[k])
    pal = Image.new("RGB", (480 * 4, 480))
    for i, k in enumerate((0, len(frames) // 3, len(frames) // 2, len(frames) - 10)):
        pal.paste(frames[k], (i * 480, 0))
    pal = pal.quantize(255, method=Image.Quantize.MEDIANCUT)
    q = [f.quantize(palette=pal, dither=Image.Dither.NONE) for f in frames]
    q[0].save(OUT / "animazioni.gif", save_all=True, append_images=q[1:], duration=[70 if i % 3 == 0 else 60 for i in range(len(q))], loop=0, optimize=True)
    print("gif:", len(q), "fotogrammi", (OUT / "animazioni.gif").stat().st_size // 1024, "KB")


if __name__ == "__main__":
    t0 = time.time()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    objs, stats = build(PIECES, OUT)
    report(stats)
    print(f"costruzione {time.time() - t0:.1f}s", flush=True)
    steps = {"viste": [views], "foto": [lambda o: photos(o, sys.argv[3] if len(sys.argv) > 3 else None)], "gif": [gif]}
    for step in steps.get(STAGE, steps["viste"] + steps["foto"] + steps["gif"]):
        t = time.time()
        step(objs)
        print(f"passo {time.time() - t:.1f}s", flush=True)
    RIG.apply(objs, RIG.matrices({}))
    export_json(RIG, OUT / "dragonet_anim.json")
    export_glb(objs, OUT / "dragonet.glb", OUT / "atlas.png")
    (OUT / "tmp.png").unlink(missing_ok=True)
    print(f"totale {time.time() - t0:.1f}s")
