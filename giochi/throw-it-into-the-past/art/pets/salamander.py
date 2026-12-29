"""EMBER, la salamandra di lava. Ossatura quadrupede; tratto unico: ciuffi di fiamma ai lati della testa e coda che brucia."""

import numpy as np

from lib import INK, Blob, V, chain, curve, ell, mix, rgb, soft
from parts import WHITE, cheeks, eyes, flat, glow, hide_lids, nostrils

OSSATURA = "quadrupede"
MOSSE = {"velocita": 1.0, "peso": 1.1, "extra": 0.5}  # extra = la fiamma, attaccata alla coda
STONE, STONE_D = rgb("7A45C8"), rgb("47238C")
LAVA, FIRE, SUN = rgb("FF5A14"), rgb("FF9A0C"), rgb("FFE438")


def cracks(col, P, mask, scale=1.0):
    """Crepe di lava: i bordi di celle irregolari."""
    g = np.array([[x, y, z] for x in range(-4, 5) for y in range(-1, 8) for z in range(-6, 4)], float) * 0.56
    g += np.random.default_rng(3).uniform(-0.2, 0.2, g.shape)
    d = np.stack([((P - c) ** 2).sum(1) for c in g], 1) ** 0.5
    d.partition(1, 1)
    edge = d[:, 1] - d[:, 0]
    col = mix(col, LAVA, soft(0.075 * scale, edge, 0.04) * mask)
    return mix(col, SUN, soft(0.028 * scale, edge, 0.02) * mask)


def skin(P, N):
    return mix(np.tile(STONE, (len(P), 1)), STONE_D, np.clip((-P[:, 2] - 0.3) / 1.6, 0, 1) * 0.6)


def pezzi():
    head = ell((0, 1.6, 0.5), (1.2, 0.72, 0.9))
    for d in (-1, 1):  # occhi sporgenti in cima
        head = head.add(ell((d * 0.6, 2.08, 0.55), (0.52, 0.52, 0.5)), 0.2)
    head = head.add(ell((0, 1.38, 0.95), (0.8, 0.36, 0.55)), 0.2)

    def head_paint(P, N):
        col = skin(P, N)
        x, y = P[:, 0], P[:, 1]
        front = P[:, 2] > 0.7
        lip = 1.46 + 0.16 * (x / 0.85) ** 2  # sorrisone largo
        chin = soft(lip + 0.02, y, 0.03) * (P[:, 2] > 0.35)
        col = mix(col, mix(np.tile(SUN, (len(P), 1)), FIRE, (1.45 - y) / 0.4), chin)
        col = cracks(col, P, (y > 2.35) & (P[:, 2] < 0.5) | (P[:, 2] < -0.05))
        col = cheeks(col, P, 0.9, 1.66, 0.2, 0.12, rgb("FF3D7A"), front=0.5)
        col = nostrils(col, P, 0.14, 1.78, front=0.9)
        w, depth = 0.55, 0.3
        low = lip - depth * np.sqrt(np.clip(1 - (x / w) ** 2, 0, 1))
        inside = (np.abs(x) < w) & (y < lip) & (y > low) & front
        col[inside] = rgb("8A0F3C")
        col[inside & (np.hypot(x / 0.34, (y - 1.17) / 0.14) < 1)] = rgb("FF5C8A")
        edge = np.minimum(np.abs(y - lip) + np.maximum(np.abs(x) - 0.82, 0), np.where(np.abs(x) < w, np.abs(y - low), 1))
        col = mix(col, INK, soft(0.028, edge, 0.012) * front)
        for d in (-1, 1):
            col[(np.abs(x - d * 0.3) < 0.07) & (y < lip - 0.02) & (y > lip - 0.14 + np.abs(x - d * 0.3) * 1.6) & front] = WHITE
        return col

    open_eyes, lids = eyes(head, 0.6, 2.13, head_paint, rx=0.33, ry=0.39, start_z=0.55, iris=("8A1F00", "FF8A0C"))
    testa = [Blob(head, head_paint, 1150, uv=1.5, front=True)] + open_eyes

    def flame(path, radii, tris):
        a, b = V(*path[0]), V(*path[-1])

        def paint(P, N):
            t = (P - a) @ (b - a) / ((b - a) @ (b - a))
            col = mix(np.tile(LAVA, (len(P), 1)), FIRE, (t - 0.2) / 0.3)
            return mix(col, SUN, (t - 0.55) / 0.3)

        return Blob(chain(path, radii), paint, tris, line=0.034, h=0.02, shade=False, ao=False)

    for d in (-1, 1):  # tre fiammelle per lato, come le branchie di un axolotl
        for y, out, up, r in ((1.94, 0.6, 0.6, 0.2), (1.58, 0.72, 0.2, 0.19), (1.22, 0.55, -0.1, 0.16)):
            root = V(d * 0.95, y, 0.22)
            path = curve(root, root + V(d * out * 0.8, up * 0.15, -0.05), root + V(d * out, up, -0.14), 6)
            testa.append(flame(path, [r, r * 1.02, r * 0.85, r * 0.6, r * 0.33, 0.015], 85))

    testa.append(flame([(0, 2.1, 0.45), (0, 2.48, 0.44), (-0.07, 2.85, 0.35), (0.12, 3.24, 0.22)], [0.24, 0.27, 0.16, 0.015], 110))  # fiammella in fronte

    body = ell((0, 0.76, -0.55), (0.76, 0.55, 1.0)).add(ell((0, 1.0, 0.05), (0.62, 0.5, 0.55)), 0.3)

    def body_paint(P, N):
        col = skin(P, N)
        col = cracks(col, P, soft(-0.72, -P[:, 1], 0.08))
        belly = soft(0.62, P[:, 1] - np.clip(P[:, 2], 0, 1) * 0.25, 0.04)
        ribs = soft(0.02, np.abs((P[:, 2] / 0.24) % 1 - 0.5) * 0.24, 0.012)
        return mix(col, mix(mix(np.tile(SUN, (len(P), 1)), FIRE, (0.6 - P[:, 1]) / 0.3), LAVA, ribs), belly)

    corpo = [Blob(body, body_paint, 700, uv=1.3)]
    for i, (y, z, r) in enumerate(((1.33, -0.55, 0.2), (1.24, -0.95, 0.17), (1.08, -1.3, 0.14))):  # sassi ardenti sulla schiena
        a = V(0, y - 0.12, z)
        corpo.append(flame([a, a + V(0, 0.22, -0.06), a + V(0, 0.4 - i * 0.05, -0.22)], [r, r * 0.65, 0.015], 70))

    path = np.concatenate((curve((0, 0.72, -1.3), (0.1, 0.35, -2.35), (0.85, 0.55, -2.3), 8), curve((0.85, 0.55, -2.3), (1.85, 0.85, -2.15), (1.76, 1.65, -1.65), 7)[1:]))
    coda = [Blob(chain(path, np.linspace(0.36, 0.14, len(path))), lambda P, N: cracks(skin(P, N), P, np.ones(len(P)), 0.8), 320)]
    t = V(1.76, 1.52, -1.67)
    fiamma = [flame([t, t + V(0.03, 0.34, 0.02), t + V(0.16, 0.8, 0.06), t + V(0.02, 1.25, 0.08)], [0.2, 0.4, 0.24, 0.015], 220)]
    for dx, h in ((-0.42, 0.78), (0.46, 0.66)):
        fiamma.append(flame([t + V(0, 0.16, 0), t + V(dx * 0.75, 0.42, 0.02), t + V(dx, h, 0.03)], [0.22, 0.17, 0.015], 80))
    fiamma.append(glow(ell(t + V(0.03, 0.38, 0.34), (0.17, 0.26, 0.1)), rgb("FFF7A0"), 50, 0.016))

    pieces = {
        "corpo": {"pivot": (0, 0.8, -0.5), "blobs": corpo},
        "testa": {"pivot": (0, 1.2, 0.2), "blobs": testa},
        "palpebre": {"pivot": (0, 2.13, 1.1), "blobs": lids, "hide": hide_lids(lids, head)},
        "coda": {"pivot": (0, 0.72, -1.3), "blobs": coda},
        "extra": {"pivot": (1.76, 1.6, -1.67), "parent": "coda", "neon": True, "blobs": fiamma},
    }
    for d, side in ((-1, "S"), (1, "D")):
        for z, end in ((0.18, "A"), (-1.08, "P")):  # zampe larghe da lucertola con tre ditone tonde
            foot = V(d * 1.02, 0.14, z + 0.16)
            shape = chain([(d * 0.5, 0.72, z), (d * 0.98, 0.52, z + 0.02), (d * 1.0, 0.16, z + 0.08)], [0.25, 0.22, 0.17]).add(ell(foot, (0.26, 0.15, 0.27)), 0.08)
            toes = []
            for k in (-1, 0, 1):
                a = np.radians(k * 40 + d * 18)
                tip = foot + V(np.sin(a) * 0.31, -0.03, np.cos(a) * 0.31)
                shape = shape.add(chain([foot, tip], [0.12, 0.1]), 0.03)
                toes.append(Blob(ell(tip + V(0, 0.01, 0.02), (0.11, 0.1, 0.11)).floor(0), flat(FIRE), 30, line=0.022, h=0.014, ao=False))
            pieces[f"zampa{end}{side}"] = {"pivot": (d * 0.55, 0.7, z), "blobs": [Blob(shape.floor(0), skin, 180, h=0.022)] + toes}
    return pieces
