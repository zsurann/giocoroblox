#!/usr/bin/env python
"""Cifre cicciotte, "1 IN", lancette e schegge: grigio chiaro (il colore lo da' il gioco). Uso: python art/scoperta/glifi.py"""

import io
import math

import numpy as np
from PIL import Image

from motore import extrude, inward, join, ngon, save, split

T = 0.145  # mezzo spessore del tratto (cifra alta 1)
INKW = 0.055  # contorno


def arc(cx, cy, rx, ry, a0, a1, n=14):
    a = np.radians(np.linspace(a0, a1, n))
    return list(zip(cx + rx * np.cos(a), cy + ry * np.sin(a)))


# linee di mezzo in un riquadro x [-w, w], y [T, 1-T]
w, lo, hi = 0.21, T, 1 - T
GLYPHS = {
    "0": [arc(0, 0.5, w + 0.02, 0.355, 0, 360, 36)],
    "1": [[(-0.17, hi - 0.17), (0.05, hi), (0.05, lo)], [(-0.15, lo), (0.22, lo)]],
    "2": [arc(0, hi - 0.19, w, 0.19, 165, -35) + [(-w, lo), (w + 0.02, lo)]],
    "3": [arc(-0.01, hi - 0.175, w - 0.01, 0.175, 155, -90) + arc(-0.01, lo + 0.19, w, 0.19, 90, -155)],
    "4": [[(0.09, hi), (-w - 0.02, 0.34), (w + 0.04, 0.34)], [(0.09, hi), (0.09, lo)]],
    "5": [[(w, hi), (-0.16, hi), (-0.19, 0.53)] + arc(-0.01, lo + 0.22, w + 0.01, 0.22, 115, -150)],
    "6": [arc(0, lo + 0.215, w, 0.215, 0, 360, 30), [(-w, lo + 0.215), (-0.19, 0.6)] + arc(0.05, 0.56, 0.24, 0.295, 170, 55)],
    "7": [[(-w, hi), (w, hi), (-0.04, lo)]],
    "8": [arc(0, hi - 0.155, w - 0.03, 0.155, 0, 360, 26), arc(0, lo + 0.19, w, 0.19, 0, 360, 30)],
    "9": [arc(0, hi - 0.215, w, 0.215, 0, 360, 30), [(w, hi - 0.215), (0.19, 0.4)] + arc(-0.05, 0.44, 0.24, 0.295, -10, -125)],
}


def one_in():
    n = [(-0.17, lo), (-0.17, hi), (0.19, lo), (0.19, hi)]
    out = [[(x - 0.85, y) for x, y in s] for s in GLYPHS["1"]]
    out += [[(-0.14, lo), (-0.14, hi)], [(x + 0.42, y) for x, y in n]]
    return out


def field(strokes, step=0.012, extra=0.0):
    """Distanza con segno dai tratti (arrotondati), su griglia. `taper`: raggio per punto."""
    pts = np.array([p for s in strokes for p in s])
    x0, y0 = pts.min(0) - 0.3
    x1, y1 = pts.max(0) + 0.3
    X, Y = np.meshgrid(np.arange(x0, x1, step), np.arange(y0, y1, step))
    d = np.full(X.shape, 1e9)
    for s in strokes:
        for a, b in zip(s[:-1], s[1:]):
            a, b = np.array(a), np.array(b)
            ab = b - a
            t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1]) / max(ab @ ab, 1e-12), 0, 1)
            d = np.minimum(d, np.hypot(X - a[0] - t * ab[0], Y - a[1] - t * ab[1]))
    return d - T - extra, x0, y0, step


def contours(d, x0, y0, step, level=0.0, tol=0.008):
    """Marching squares: anelli con la materia (d < level) a sinistra."""
    inside = d < level
    next_of, at = {}, {}

    def point(a, b):
        key = (a, b) if a < b else (b, a)
        if key not in at:
            t = (level - d[a]) / (d[b] - d[a])
            at[key] = (x0 + step * (a[1] + t * (b[1] - a[1])), y0 + step * (a[0] + t * (b[0] - a[0])))
        return key

    code = inside[:-1, :-1] * 1 + inside[:-1, 1:] * 2 + inside[1:, 1:] * 4 + inside[1:, :-1] * 8
    for i, j in np.argwhere((code > 0) & (code < 15)):
        c = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]  # antiorario
        cross = [(k, point(c[k], c[(k + 1) % 4]), inside[c[k]]) for k in range(4) if inside[c[k]] != inside[c[(k + 1) % 4]]]
        for n, (_, p, leaves) in enumerate(cross):
            if leaves:  # da dove esco dalla materia a dove ci rientro
                next_of[p] = cross[(n + 1) % len(cross)][1]
    loops = []
    while next_of:
        k = start = next(iter(next_of))
        loop = []
        while k in next_of:
            loop.append(at[k])
            k = next_of.pop(k)
            if k == start:
                break
        if len(loop) > 8:
            loops.append(simplify(np.array(loop), tol))
    loops.sort(key=lambda l: -np.ptp(l[:, 0]) * np.ptp(l[:, 1]))
    return loops


def simplify(p, tol):
    def dp(a, b):
        if b - a < 2:
            return []
        s = q[a]
        e = q[b] - s
        r = q[a + 1 : b] - s
        dist = np.abs(r[:, 0] * e[1] - r[:, 1] * e[0]) / max(np.linalg.norm(e), 1e-9)
        k = int(np.argmax(dist))
        return dp(a, a + 1 + k) + [a + 1 + k] + dp(a + 1 + k, b) if dist[k] > tol else []

    q = np.vstack((p, p[:1]))
    far = int(np.argmax(((p - p[0]) ** 2).sum(1)))
    return q[[0] + dp(0, far) + [far] + dp(far, len(p))]


def bodies(loops, depth, bevel, z=0.0):
    """Estrude ogni corpo coi suoi buchi (un "1 IN" ne ha tre)."""
    outer = [l for l in loops if _ccw(l)]
    meshes = []
    for o in outer:
        holes = [l for l in loops if not _ccw(l) and _within(l[0], o)]
        v, f = extrude([o, *holes], depth, bevel, back=False)
        meshes.append((v + (0, 0, z), f))
    return join(*meshes)


def _within(p, l):
    a, b = l, np.roll(l, -1, 0)
    cross = (a[:, 1] > p[1]) != (b[:, 1] > p[1])
    x = a[:, 0] + (p[1] - a[:, 1]) / np.where(cross, b[:, 1] - a[:, 1], 1) * (b[:, 0] - a[:, 0])
    return int((cross & (x > p[0])).sum()) % 2 == 1


def glyph(strokes, tol=0.008):
    """(faccia smussata, lastra di contorno dietro, anelli della faccia)."""
    d = field(strokes)
    loops = contours(*d, tol=tol)
    # la lastra d'inchiostro: la stessa sagoma piu' larga, dietro
    wide = contours(*d, level=INKW, tol=0.012)
    return bodies(loops, 0.35, 0.065), bodies(wide, 0.1, 0.02, -0.125), loops


def paint(x, y, n_z, d, height):
    """Grigio chiaro lucido: alto bianco, basso piu' scuro, bordo ombreggiato, riflesso a virgola."""
    v = 0.74 + 0.2 * np.clip(y / height, 0, 1)
    v -= 0.2 * np.clip((d + 0.075) / 0.075, 0, 1)  # lo smusso
    band = np.clip((y / height - 0.55) / 0.05, 0, 1) * 0.04
    gloss = np.clip(1 - np.abs(d + 0.085) / 0.022, 0, 1) * np.clip((y / height - 0.62) / 0.12, 0, 1)
    return np.clip(v + band + gloss * 0.3, 0.3, 1)


def atlas(items, size=512, cols=4):
    """items {nome: (faccia, lastra, tratti o None)} -> mesh con UV (proiezione frontale in celle) e PNG."""
    rows = math.ceil(len(items) / cols)
    cell = np.array((size / cols, size / rows))
    img = np.full((size, size), 0.86)
    ink = 0.08
    img[-16:, :16] = ink
    meshes = {}
    for k, (name, (face, back, loops)) in enumerate(items.items()):
        v, f, nrm = split(*face, 55)
        low, high = v[:, :2].min(0), v[:, :2].max(0)
        scale = ((cell - 8) / (high - low)).min()
        corner = np.array((k % cols, k // cols)) * cell + 4  # pixel, origine in alto
        uv = ((v[:, :2] - low) * scale * (1, -1) + corner + (0, cell[1] - 8)) / size
        # texture: distanza di ogni pixel dal contorno della faccia
        px = np.arange(int(cell[0])) + int(k % cols * cell[0])
        py = np.arange(int(cell[1])) + int(k // cols * cell[1])
        PX, PY = np.meshgrid(px, py)
        X = (PX + 0.5 - corner[0]) / scale + low[0]
        Y = (corner[1] + cell[1] - 8 - PY - 0.5) / scale + low[1]
        dist = np.full(X.shape, 1e9)
        for loop in loops:
            for a, b in zip(loop, np.roll(loop, -1, 0)):
                ab = b - a
                t = np.clip(((X - a[0]) * ab[0] + (Y - a[1]) * ab[1]) / max(ab @ ab, 1e-12), 0, 1)
                dist = np.minimum(dist, np.hypot(X - a[0] - t * ab[0], Y - a[1] - t * ab[1]))
        img[PY, PX] = paint(X - low[0], Y - low[1], 0, -dist, high[1] - low[1])
        bv, bf, bn = split(*back, 55)
        meshes[name] = (
            np.concatenate((v, bv)),
            np.concatenate((nrm, bn)),
            np.concatenate((uv, np.tile((6 / size, 1 - 6 / size), (len(bv), 1)))),
            np.concatenate((f, bf + len(v))).ravel(),
        )
    img[-16:, :16] = ink
    png = io.BytesIO()
    Image.fromarray((img * 255).astype(np.uint8)).convert("RGB").save(png, "PNG")
    return meshes, png.getvalue()


def dense(loop, step=0.03):
    out = []
    for a, b in zip(loop, np.roll(loop, -1, 0)):
        n = max(1, int(np.linalg.norm(b - a) / step))
        out += [a + (b - a) * i / n for i in range(n)]
    return np.array(out)


def solid(loop, depth, bevel):
    """Lancette e schegge: sagoma estrusa con lastra di contorno."""
    loop = loop if _ccw(loop) else loop[::-1]
    face = extrude([loop], depth, bevel, back=False)
    back = bodies([loop - inward(loop) * INKW], 0.08, 0.02, 0.04 - depth / 2)
    return face, back, [loop]


def _ccw(l):
    return np.sum(l[:, 0] * np.roll(l[:, 1], -1) - np.roll(l[:, 0], -1) * l[:, 1]) > 0


def main():
    items = {f"d{c}": glyph(s) for c, s in GLYPHS.items()}
    comma = [[(0.02, 0.15), (0.02, 0.14)], [(0.02, 0.14), (-0.07, -0.05)]]
    items["dcomma"] = glyph(comma)
    items["dtext"] = glyph(one_in(), tol=0.011)
    for name, (face, back, loops) in items.items():  # centrate in x (dtext compreso)
        x = (face[0][:, 0].min() + face[0][:, 0].max()) / 2
        items[name] = ((face[0] - (x, 0, 0), face[1]), (back[0] - (x, 0, 0), back[1]), [l - (x, 0) for l in loops])
    # lancette: perno nell'origine, lunghe 1,8, verso l'alto
    spade = np.array([(-0.1, -0.2), (0.1, -0.2), (0.11, 0.95), (0.3, 1.12), (0.0, 1.6), (-0.3, 1.12), (-0.11, 0.95)])
    arrow = np.array([(-0.13, -0.2), (0.13, -0.2), (0.07, 1.15), (0.26, 1.15), (0.0, 1.6), (-0.26, 1.15), (-0.07, 1.15)])
    for name, loop in (("hand_a", spade), ("hand_b", arrow)):
        face, back, loops = solid(loop, 0.16, 0.05)
        hub = extrude([ngon(12, 0.22)], 0.24, 0.07, back=False)
        items[name] = (join(face, (hub[0] + (0, 0, 0.02), hub[1])), back, loops)
    shards = [
        [(-0.5, -0.25), (0.15, -0.4), (0.5, 0.05), (-0.05, 0.42)],
        [(-0.5, 0.05), (-0.1, -0.35), (0.5, -0.2), (0.28, 0.15), (0.05, 0.38)],
        [(-0.5, -0.35), (0.5, -0.1), (-0.15, 0.4)],
    ]
    for i, loop in enumerate(shards):
        items[f"shard_{i + 1}"] = solid(np.array(loop), 0.24, 0.08)
    save("glyph", *atlas(items))


if __name__ == "__main__":
    main()
