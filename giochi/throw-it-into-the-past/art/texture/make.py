#!/usr/bin/env python3
"""Le materie dipinte del mondo: piastrelle 512 px senza giunte, e le MaterialVariant che le usano.

Uso: python3 art/texture/make.py     (numpy, Pillow)
Scrive art/texture/<nome>.png e src/materials.model.json con i numeri di art/texture/assets.json (0 = non caricata:
nessuna variante, il gioco usa la materia di serie). Ripetibile: stesso seme, stessi pixel.

Sono quasi bianche con le ombre viola-blu: il colore lo dà il codice (Part.Color), come la tinta dei pet.
"""

import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
N, S = 512, 2  # lato, e quante volte più grande si disegna
BIG = N * S
# nome -> (materie di serie che ricopre, stud per piastrella)
MATERIALS = {
    "grass": (["Grass"], 26),
    "sand": (["Sand"], 22),
    "stone": (["Cobblestone"], 16),
    "wood": (["WoodPlanks"], 10),
    "metal": (["Metal"], 9),
    "marble": (["Marble", "Concrete"], 20),
    "rock": (["Slate", "Granite"], 18),
    "snow": (["Snow"], 22),
    "rug": (["Fabric"], 12),  # tappeti d'arrivo e pedane
    "water": (["Glass:Water"], 16),  # solo lo stagno (Palette.skin), non ogni vetro del gioco
}
# tono 0..1 -> colore: ombra viola, mezzo lilla, luce bianca
RAMP = [(0.0, (92, 72, 176)), (0.45, (178, 164, 232)), (0.75, (228, 224, 248)), (0.9, (248, 248, 252)), (1.0, (255, 255, 255))]

y, x = np.mgrid[0:N, 0:N] / N


def noise(seed, cells):
    """Macchie morbide che si ripetono: rumore filtrato in frequenza, in -1..1."""
    f = np.fft.fftfreq(N) * N
    k = np.hypot(*np.meshgrid(f, f))
    a = np.real(np.fft.ifft2(np.fft.fft2(np.random.default_rng(seed).standard_normal((N, N))) * np.exp(-((k / cells) ** 2))))
    return a / np.abs(a).max()


def voronoi(seed, side, warp=0.0):
    """Sassi ripetibili: distanza dal bordo (0 sul bordo), numero del sasso e posizione rispetto al suo centro."""
    rng = np.random.default_rng(seed)
    u = x + warp * noise(seed + 1, 6)
    v = y + warp * noise(seed + 2, 6)
    d, dx, dy = [], [], []
    for row in range(side):
        for col in range(side):
            cx = (col + 0.5 * (row % 2) + rng.uniform(0.2, 0.8)) / side
            cy = (row + rng.uniform(0.2, 0.8)) / side
            ax, ay = (u - cx + 0.5) % 1 - 0.5, (v - cy + 0.5) % 1 - 0.5
            d.append(np.hypot(ax, ay))
            dx.append(ax * side)
            dy.append(ay * side)
    d = np.stack(d)
    order = np.argsort(d, axis=0)[:2]
    near = np.take_along_axis(d, order, 0)
    cell = order[0]
    pick = lambda a: np.take_along_axis(np.stack(a), cell[None], 0)[0]
    return (near[1] - near[0]) * side, cell, pick(dx), pick(dy)


def smooth(a, b, t):
    t = np.clip((t - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Paint:
    """Pennellate sopra un fondo: disegnate in grande, ripetute ai nove lati perché non si vedano giunte."""

    def __init__(self, base):
        self.image = Image.fromarray(np.uint8(np.clip(base, 0, 1) * 255), "L").resize((BIG, BIG), Image.BICUBIC)
        self.draw = ImageDraw.Draw(self.image)

    def poly(self, points, tone):
        for ox in (-BIG, 0, BIG):
            for oy in (-BIG, 0, BIG):
                self.draw.polygon([(px * S + ox, py * S + oy) for px, py in points], fill=int(tone * 255))

    def dot(self, px, py, rx, ry, tone):
        for ox in (-BIG, 0, BIG):
            for oy in (-BIG, 0, BIG):
                cx, cy = px * S + ox, py * S + oy
                self.draw.ellipse([cx - rx * S, cy - ry * S, cx + rx * S, cy + ry * S], fill=int(tone * 255))

    def line(self, points, tone, width):
        for ox in (-BIG, 0, BIG):
            for oy in (-BIG, 0, BIG):
                self.draw.line([(px * S + ox, py * S + oy) for px, py in points], fill=int(tone * 255), width=int(width * S), joint="curve")

    def star(self, px, py, r, tone=1.0):
        t = r * 0.22
        self.poly([(px, py - r), (px + t, py - t), (px + r, py), (px + t, py + t), (px, py + r), (px - t, py + t), (px - r, py), (px - t, py - t)], tone)

    def done(self):
        return np.asarray(self.image.resize((N, N), Image.LANCZOS), float) / 255


def spots(seed, count):
    """Punti sparsi ma non ammucchiati: uno per casella di una griglia."""
    rng = np.random.default_rng(seed)
    side = int(np.ceil(np.sqrt(count)))
    step = N / side
    for row in range(side):
        for col in range(side):
            yield (col + rng.uniform(0.1, 0.9)) * step, (row + rng.uniform(0.1, 0.9)) * step, rng


def grass():
    p = Paint(0.80 + 0.13 * noise(1, 5) + 0.04 * noise(2, 12))
    for px, py, rng in spots(3, 64):  # ciuffi grossi: ombra sotto, punte chiare
        h = rng.uniform(22, 38)
        p.dot(px, py + 3, h * 0.55, h * 0.2, 0.55)
        for lean, k in ((-0.55, 0.75), (0.55, 0.8), (0.04, 1.0)):
            tip = (px + lean * h * 0.8, py - h * k)
            p.poly([(px - 7, py), (tip[0], tip[1]), (px + 7, py)], 0.69)
            p.poly([(px - 3, py - h * 0.25), (tip[0], tip[1]), (px + 4, py - h * 0.28)], 1.0)
    for px, py, rng in spots(4, 16):
        p.dot(px, py, 4, 4, 1.0)
    return p.done()


def sand():
    wave = np.sin(2 * np.pi * (5 * y + x + 0.35 * noise(10, 3)))
    p = Paint(0.86 + 0.07 * noise(11, 6) + 0.09 * smooth(0.55, 1, wave) - 0.10 * smooth(0.6, 1, -wave))
    for px, py, rng in spots(12, 25):
        r = rng.uniform(5, 11)
        p.dot(px + 2, py + 3, r, r * 0.7, 0.58)
        p.dot(px, py, r, r * 0.72, 0.88)
        p.dot(px - r * 0.3, py - r * 0.25, r * 0.4, r * 0.25, 1.0)
    return p.done()


def stones(seed, side, warp, gap, round_):
    edge, cell, dx, dy = voronoi(seed, side, warp)
    tone = np.random.default_rng(seed + 5).uniform(0.78, 0.92, side * side)[cell]
    body = tone - 0.30 * (dx + dy) * round_ + 0.05 * noise(seed + 7, 14)  # luce dall'alto a sinistra
    body -= 0.22 * (1 - smooth(gap, gap + 0.22, edge)) * smooth(-0.25, 0.25, dx + dy)  # ombra sul fianco basso
    body += 0.18 * (1 - smooth(gap, gap + 0.14, edge)) * smooth(-0.1, 0.35, -(dx + dy))  # filo di luce in alto
    glint = 1 - smooth(0.07, 0.11, np.hypot((dx + 0.2) * 1.0, (dy + 0.2) * 1.7))
    body = body + 0.25 * glint
    out = np.where(edge < gap, 0.47, np.clip(body, 0, 1))
    return np.where((edge >= gap) & (edge < gap + 0.03), 0.64, out)


def stone():
    return stones(20, 4, 0.018, 0.09, 0.55)


def rock():
    edge, cell, dx, dy = voronoi(30, 3, 0.04)
    tone = np.random.default_rng(31).uniform(0.74, 0.94, 9)[cell]
    facet = np.where(dx * 0.6 + dy < -0.08, 0.10, np.where(dx - dy * 0.3 > 0.16, -0.10, 0.0))  # facce piatte
    body = tone + facet + 0.04 * noise(32, 10)
    return np.clip(np.where(edge < 0.045, 0.50, body + 0.10 * (1 - smooth(0.045, 0.16, edge))), 0, 1)


def wood():
    planks = 4
    row = np.floor(y * planks).astype(int)
    in_ = (y * planks) % 1
    tone = np.array([0.86, 0.80, 0.90, 0.83])[row]
    base = tone - 0.14 * smooth(0.55, 1.0, in_) + 0.10 * (1 - smooth(0.05, 0.22, in_)) + 0.035 * noise(40, 8)
    p = Paint(base)
    rng = np.random.default_rng(41)
    h = N / planks
    for i in range(planks):
        top = i * h
        for _ in range(4):  # venature
            gx, gy, long = rng.uniform(0, N), top + rng.uniform(0.25, 0.75) * h, rng.uniform(70, 190)
            p.line([(gx + long * t / 8, gy + 4 * np.sin(t / 8 * np.pi)) for t in range(9)], 0.66, 4)
        if i % 2 == 0:  # nodo
            kx, ky = rng.uniform(0, N), top + h * 0.5
            p.dot(kx, ky, 20, 11, 0.6)
            p.dot(kx, ky, 11, 6, 0.8)
        cut = rng.uniform(0, N)
        p.line([(cut, top), (cut, top + h)], 0.35, 7)
        for nail in (cut - 14, cut + 14):
            p.dot(nail, top + h * 0.5, 4.5, 4.5, 0.45)
        p.line([(-10, top), (N + 10, top)], 0.33, 9)
        p.line([(-10, top + 7), (N + 10, top + 7)], 1.0, 4)
    return p.done()


def metal():
    band = np.sin(2 * np.pi * (2 * x + 2 * y + 0.12 * noise(50, 3)))
    p = Paint(0.82 + 0.17 * smooth(0.45, 0.95, band) - 0.09 * smooth(0.5, 1, -band) + 0.05 * noise(51, 5))
    for px, py, rng in spots(52, 9):
        p.star(px, py, rng.uniform(9, 20))
    return p.done()


def marble():
    swirl = np.sin(2 * np.pi * (x + 2 * y + 1.1 * noise(60, 4)))
    vein = 1 - smooth(0.0, 0.16, np.abs(swirl))
    thin = 1 - smooth(0.0, 0.07, np.abs(np.sin(2 * np.pi * (2 * x - y + 0.9 * noise(61, 5)))))
    return np.clip(0.90 + 0.07 * noise(62, 4) - 0.20 * vein - 0.09 * thin * smooth(0, 0.5, noise(63, 3)), 0, 1)


def snow():
    soft = noise(70, 5)
    p = Paint(0.91 + 0.09 * smooth(-0.2, 0.6, soft) - 0.13 * smooth(0.15, 0.75, -soft))
    for px, py, rng in spots(71, 20):
        p.star(px, py, rng.uniform(5, 12))
    return p.done()


def rug():
    a, b = (x + y) * 4 % 1, (x - y) * 4 % 1
    seam = np.minimum(np.minimum(a, 1 - a), np.minimum(b, 1 - b))
    p = Paint(0.80 + 0.04 * noise(90, 6) - 0.34 * (1 - smooth(0.05, 0.1, seam)) + 0.14 * (1 - smooth(0.1, 0.2, seam)))
    for i in range(8):
        for j in range(8):
            if (i + j) % 2:  # il centro di ogni rombo
                p.star(i * N / 8, j * N / 8, 22)
    return p.done()


def water():
    edge = voronoi(80, 4, 0.05)[0]
    deep = 0.68 + 0.10 * noise(81, 4)
    p = Paint(deep + 0.32 * (1 - smooth(0.02, 0.17, edge)))
    for px, py, rng in spots(82, 9):
        p.star(px, py, rng.uniform(7, 13))
    return p.done()


def colored(tone):
    at, colors = zip(*RAMP)
    rgb = np.stack([np.interp(tone, at, [c[i] for c in colors]) for i in range(3)], -1)
    return Image.fromarray(np.uint8(np.round(rgb)), "RGB")


def main():
    ids_file = HERE / "assets.json"
    ids = json.loads(ids_file.read_text()) if ids_file.exists() else {}
    variants = []
    for name, (bases, studs) in MATERIALS.items():
        colored(globals()[name]()).save(HERE / f"{name}.png", optimize=True)
        ids.setdefault(name, 0)
        for base in bases:
            material, _, variant = base.partition(":")
            if ids[name]:
                props = {"BaseMaterial": material, "ColorMap": f"rbxassetid://{ids[name]}", "StudsPerTile": studs}
                variants.append({"Name": f"TIITP_{variant or material}", "ClassName": "MaterialVariant", "Properties": props})
    ids_file.write_text(json.dumps(ids, indent=1) + "\n")
    model = {"ClassName": "MaterialService", "Children": variants}
    (HERE.parent.parent / "src" / "materials.model.json").write_text(json.dumps(model, indent=1) + "\n")
    print(f"{len(MATERIALS)} piastrelle, {len(variants)} varianti")


if __name__ == "__main__":
    main()
