"""RUNE, il corvo vichingo (pal_raven). Tratto unico: elmo d'acciaio con grandi corna ricurve e runa di ghiaccio."""

import numpy as np

from lib import Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import cheeks, eyes, flat, hide_lids, horn, spot

OSSATURA = "uccello"
MOSSE = {"velocita": 0.95, "extra": 0.15}
SKIN, SKIN_D = rgb("5B45E0"), rgb("32209A")
CYAN, ICE = rgb("16D8F5"), rgb("C8FAFF")
GOLD, ORANGE = rgb("FFC31F"), rgb("F27A05")
STEEL, STEEL_D, INK = rgb("D5E2FF"), rgb("7F93DD"), rgb("22103A")


def skin(P, N):
    return mix(flat(SKIN)(P, N), SKIN_D, np.clip((-P[:, 2] - 0.1) / 1.4, 0, 1) * 0.6)


def pezzi():
    head = ell((0, 2.0, 0.1), (1.03, 0.9, 0.9))
    for d in (-1, 1):  # guance arruffate, a punte morbide
        head = head.add(chain([(d * 0.6, 1.66, 0.2), (d * 1.2, 1.5, 0.08)], [0.3, 0.04]), 0.14)

    def head_paint(P, N):
        col = skin(P, N)
        for d in (-1, 1):
            col = spot(col, P, (d * 0.52, 2.06), 0.47, 0.52, rgb("9D8BFF"), 0.12, 0.25)
        return cheeks(col, P, 0.77, 1.6, rx=0.22, ry=0.13)

    open_eyes, lids = eyes(head, 0.52, 2.08, head_paint, rx=0.33, ry=0.39, iris=("0A4A9C", "35F0FF"))

    def beak_paint(P, N):
        col = mix(GOLD, ORANGE, (1.8 - P[:, 1]) / 0.45)
        col = mix(col, rgb("FFF2B0"), soft(0.07, np.abs(P[:, 0]), 0.05) * (N[:, 1] > 0.35))
        return mix(col, INK, soft(0.022, np.abs(P[:, 1] - (1.62 - (P[:, 2] - 0.9) * 0.34)), 0.012) * (P[:, 2] > 0.98))  # taglio del becco

    beak = chain([(0, 1.72, 0.82), (0, 1.66, 1.22), (0, 1.51, 1.58), (0, 1.38, 1.76)], [0.3, 0.2, 0.1, 0.03])
    testa = [Blob(head, head_paint, 1080, uv=1.4, front=True)] + open_eyes + [Blob(beak, beak_paint, 260, uv=1.6, h=0.022)]

    dome = ell((0, 2.58, 0.02), (0.99, 0.66, 0.92)).floor(2.5)

    def dome_paint(P, N):
        col = mix(STEEL_D, STEEL, (P[:, 1] - 2.55) / 0.5)
        ang = np.arctan2(P[:, 0], P[:, 2] - 0.02)
        col = mix(col, GOLD, soft(0.1, np.abs(P[:, 0]), 0.02))  # cresta
        band = soft(2.7, P[:, 1], 0.02)
        col = mix(col, GOLD, band)
        dots = np.hypot(((ang / 0.42) % 1 - 0.5) * 0.4, P[:, 1] - 2.6)
        return mix(col, ICE, soft(0.055, dots, 0.02) * band * (np.abs(ang) > 0.45))

    A = frame((0, 0.1, 1))
    o = V(0, 2.8, 0.91)
    shield = plate(o, A, [(0, -0.42), (0.33, 0), (0, 0.38), (-0.33, 0)], 0.16, 0.05)

    def rune_paint(P, N):
        q = (P - o) @ A.T
        x, y = q[:, 0], q[:, 1]
        r = np.abs(x) / 0.33 + np.abs(y + 0.02) / 0.4
        col = mix(np.tile(GOLD, (len(P), 1)), rgb("14307A"), soft(0.76, r, 0.04))
        stem = np.hypot(x + 0.02, np.maximum(np.abs(y) - 0.2, 0))
        for y0 in (0.11, -0.03):  # runa a forma di F
            t = np.clip((x * 0.14 + (y - y0) * 0.09) / (0.14**2 + 0.09**2), 0, 1)
            stem = np.minimum(stem, np.hypot(x - t * 0.14, y - y0 - t * 0.09))
        return mix(col, ICE, soft(0.032, stem, 0.012))

    extra = [Blob(dome, dome_paint, 380, h=0.024), Blob(shield, rune_paint, 100, uv=2.2, h=0.018)]
    for d in (-1, 1):
        extra.append(horn((d * 0.76, 2.82, 0.0), (d * 1.55, 2.74, -0.03), (d * 1.44, 3.25, -0.1), r=0.25, tris=140))
        extra.append(Blob(chain([(d * 0.82, 2.82, 0.0), (d * 0.98, 2.82, 0.0)], [0.29, 0.29]), flat(GOLD), 60, line=0.03, h=0.022))

    body = ell((0, 0.9, -0.08), (0.65, 0.63, 0.65)).add(ell((0, 1.3, -0.02), (0.5, 0.42, 0.48)), 0.3)

    def body_paint(P, N):
        col = skin(P, N)
        x, y = np.abs(P[:, 0]), P[:, 1]
        zig = 0.72 - 0.16 * np.abs((x / 0.3) % 1 - 0.5) * 2 + x * x * 0.7
        bib = (y > zig) & (x < 0.55) & (P[:, 2] > 0.12)
        return np.where(bib[:, None], mix(CYAN, ICE, (y - 0.8) / 0.55), col)

    corpo = [Blob(body, body_paint, 470, uv=1.2)]

    def ala(d):
        root = V(d * 0.5, 1.18, -0.24)
        s = ell(root + V(d * 0.2, 0.04, 0), (0.36, 0.3, 0.18))
        for end, r in (((1.18, 0.62, -0.3), 0.2), ((1.34, 0.12, -0.38), 0.19), ((1.14, -0.34, -0.4), 0.17), ((0.76, -0.68, -0.36), 0.15)):
            tip = root + V(d * end[0], end[1], end[2])
            s = s.add(chain([root + V(d * 0.15, 0, 0), (root + tip) / 2 + V(d * 0.03, 0.08, 0), tip], [0.2, r, 0.03]), 0.08)

        def paint(P, N):
            r = np.hypot((P[:, 0] - root[0]) * d, P[:, 1] - root[1])
            col = mix(SKIN_D, SKIN, (r - 0.3) / 0.3)
            col = mix(col, rgb("2A86FF"), (r - 0.65) / 0.25)
            return mix(col, CYAN, soft(-1.02, -r, 0.08))

        return [Blob(s, paint, 420, uv=1.2, h=0.022)]

    coda = []
    for x, y, z, r in ((0, 0.4, -1.92, 0.2), (-0.45, 0.45, -1.8, 0.17), (0.45, 0.45, -1.8, 0.17)):
        path = curve((x * 0.2, 0.82, -0.45), (x * 0.6, 0.45, -1.1), (x, y, z), 7)
        paint = lambda P, N: mix(mix(SKIN_D, rgb("2A86FF"), (-P[:, 2] - 0.8) / 0.4), CYAN, soft(-1.5, P[:, 2], 0.2))
        coda.append(Blob(chain(path, [0.18, 0.2, r + 0.01, r, r * 0.85, r * 0.55, 0.03]), paint, 140, h=0.024))

    def zampa(d):
        x = d * 0.34
        s = chain([(x, 0.55, -0.02), (x, 0.12, 0.08)], [0.13, 0.11])
        for dx, dz in ((-0.2, 0.42), (0.02, 0.52), (0.24, 0.4)):
            s = s.add(chain([(x, 0.11, 0.08), (x + d * dx, 0.08, 0.08 + dz)], [0.11, 0.05]), 0.05)
        s = s.add(chain([(x, 0.11, 0.08), (x, 0.08, -0.25)], [0.1, 0.05]), 0.05)
        return [Blob(s.floor(0), lambda P, N: mix(ORANGE, GOLD, P[:, 1] / 0.3), 260, h=0.02)]

    return {
        "corpo": {"pivot": (0, 0.6, -0.05), "blobs": corpo},
        "testa": {"pivot": (0, 1.38, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.08, 0.8), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 2.6, 0.0), "blobs": extra},
        "alaS": {"pivot": (-0.54, 1.18, -0.24), "blobs": ala(-1)},
        "alaD": {"pivot": (0.54, 1.18, -0.24), "blobs": ala(1)},
        "coda": {"pivot": (0, 0.82, -0.5), "blobs": coda},
        "zampaS": {"pivot": (-0.34, 0.5, 0.0), "blobs": zampa(-1)},
        "zampaD": {"pivot": (0.34, 0.5, 0.0), "blobs": zampa(1)},
    }
