"""GOLDIE, lo scarabeo del faraone (pal_scarab). Tratto unico: il sole d'oro tenuto fra le corna."""

import numpy as np

from lib import Blob, V, chain, curve, ell, mix, rgb, soft
from parts import cheeks, eyes, flat, hide_lids, mouth, spot

OSSATURA = "insetto"
MOSSE = {"velocita": 1.15, "peso": 0.8, "extra": 0.25}
LAPIS, LAPIS_D = rgb("2F62FF"), rgb("1A2FB0")
GOLD, GOLD_D, LIGHT = rgb("FFC81A"), rgb("F0800A"), rgb("FFF0A0")
TURQ, WHITE = rgb("14E0D0"), rgb("FFFFFF")


def gold(P, N):
    return mix(GOLD_D, GOLD, (P[:, 1] - 0.2) / 1.1)


def lapis(P, N):
    return mix(flat(LAPIS)(P, N), LAPIS_D, np.clip((-P[:, 2] - 0.1) / 1.2, 0, 1) * 0.6)


def pezzi():
    head = ell((0, 1.72, 0.42), (1.1, 0.86, 0.83))
    for d in (-1, 1):
        head = head.add(ell((d * 0.55, 1.45, 0.72), (0.5, 0.36, 0.43)), 0.2)

    def head_paint(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        col = lapis(P, N)
        col = spot(col, P, (0, 1.32), 0.62, 0.34, rgb("8FC0FF"), 0.3, 0.7)  # muso chiaro
        nemes = soft(0.16, np.abs((np.hypot(x, (y - 1.2) * 0.8) / 0.24) % 1 - 0.5), 0.05)  # strisce del faraone
        col = mix(col, GOLD, nemes * (z < 0.55) * (np.abs(x) > 0.35))
        band = soft(0.075, np.abs(y - (2.32 - 0.14 * x * x)), 0.02) * (z > 0)
        col = mix(col, GOLD, band)
        col = mix(col, TURQ, soft(1.0, np.hypot(x / 0.11, (y - 2.32) / 0.11), 0.2) * (z > 0.6))
        col = cheeks(col, P, 0.75, 1.36, rx=0.23, ry=0.13)
        return mouth(col, P, 1.34, w=0.22, depth=0.17, fang=False, front=0.7)

    open_eyes, lids = eyes(head, 0.5, 1.8, head_paint, rx=0.33, ry=0.4, iris=("7A2A00", "FFB52E"))
    testa = [Blob(head, head_paint, 1020, uv=1.4, front=True)] + open_eyes

    sun_c = V(0, 2.9, 0.42)

    def sun_paint(P, N):
        r = np.hypot(P[:, 0], P[:, 1] - sun_c[1])
        col = mix(LIGHT, rgb("FF7A00"), (r - 0.08) / 0.24)
        a = np.arctan2(P[:, 1] - sun_c[1], P[:, 0])
        col = mix(col, LIGHT, soft(0.2, np.abs((a / (np.pi / 6)) % 1 - 0.5), 0.1) * (r > 0.23) * 0.8)
        col = mix(col, TURQ, soft(-0.36, -r, 0.015))
        return mix(col, WHITE, soft(1.0, np.hypot((P[:, 0] + 0.14) / 0.09, (P[:, 1] - 3.05) / 0.065), 0.3))

    extra = [Blob(ell(sun_c, (0.45, 0.45, 0.2)), sun_paint, 300, uv=2.0, h=0.022, shade=False)]
    for d in (-1, 1):
        path = curve((d * 0.34, 2.42, 0.42), (d * 1.12, 2.72, 0.4), (d * 0.46, 3.36, 0.34), 9)
        extra.append(Blob(chain(path, [0.17, 0.17, 0.16, 0.14, 0.125, 0.105, 0.085, 0.06, 0.03]), lambda P, N: mix(GOLD, LIGHT, (P[:, 1] - 2.7) / 0.6), 160, h=0.022))

    body = ell((0, 1.02, -0.38), (0.92, 0.72, 0.9))

    def body_paint(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        col = gold(P, N)
        col = mix(col, lapis(P, N), soft(-1.22, -(y + 0.25 * np.abs(x)), 0.04) * (z < 0.1))  # dorso
        col = mix(col, GOLD_D, soft(0.06, np.abs((y / 0.22) % 1 - 0.5), 0.03) * (z > -0.1) * (y < 1.1))  # pancia a segmenti
        col = mix(col, GOLD, soft(0.05, np.abs(x), 0.02) * (z < -0.2))  # riga sul dorso
        return col

    gem = ell((0, 0.92, 0.5), (0.2, 0.24, 0.12))
    gem_paint = lambda P, N: mix(mix(TURQ, rgb("C8FFF8"), (P[:, 1] - 0.95) / 0.15), GOLD, soft(-0.75, -np.hypot(P[:, 0] / 0.2, (P[:, 1] - 0.92) / 0.24), 0.08))
    corpo = [Blob(body, body_paint, 470, uv=1.2), Blob(gem, gem_paint, 90, uv=2.0, h=0.018)]

    def ala(d):
        root = V(d * 0.5, 1.34, -0.62)
        u = V(d * 0.8, 0.6, -0.04)
        u /= np.linalg.norm(u)
        side = np.cross(V(0, 0, 1), u) * d  # verso l'alto
        A = np.array((u, side, np.cross(u, side)))
        c = root + u * 0.93

        def shell_paint(P, N):
            q = (P - c) @ A.T
            r = np.hypot(q[:, 0] / 1.04, q[:, 1] / 0.56)
            col = mix(LAPIS_D, LAPIS, (q[:, 0] + 0.6) / 1.0)
            col = mix(col, rgb("45C8FF"), (q[:, 0] - 0.3) / 0.6)
            for k in (-0.2, 0.14):
                col = mix(col, TURQ, soft(0.028, np.abs(q[:, 1] - k * (1 - (q[:, 0] / 1.1) ** 2)), 0.015) * (r < 0.7))
            col = mix(col, GOLD, soft(-0.76, -r, 0.04))
            return mix(col, WHITE, soft(1.0, np.hypot((q[:, 0] - 0.35) / 0.2, (q[:, 1] - 0.24) / 0.07), 0.3) * 0.9)

        v = V(d * 0.99, -0.12, -0.06)
        v /= np.linalg.norm(v)
        s2 = np.cross(V(0, 0, 1), v) * d
        B = np.array((v, s2, np.cross(v, s2)))
        c2 = root + v * 0.8 + V(0, -0.02, -0.12)

        def film_paint(P, N):
            q = (P - c2) @ B.T
            col = mix(TURQ, rgb("D8FFFB"), (q[:, 0] + 0.2) / 0.9)
            for k in (-0.12, 0.08):
                col = mix(col, rgb("0AA8D8"), soft(0.022, np.abs(q[:, 1] - k * (1 + q[:, 0])), 0.012))
            return col

        return [Blob(ell(c, (1.04, 0.56, 0.17), A), shell_paint, 370, uv=1.3, h=0.022), Blob(ell(c2, (0.9, 0.34, 0.08), B), film_paint, 200, h=0.018)]

    def zampe(d):
        s = chain([(d * 0.5, 0.86, 0.1), (d * 0.5, 0.86, -0.74)], [0.15, 0.15])  # sbarra nascosta nel corpo
        for z0, z, zf, w in ((0.05, 0.42, 0.78, 1.0), (-0.38, -0.36, -0.36, 1.1), (-0.72, -0.98, -1.18, 1.0)):
            s = s.add(chain([(d * 0.45, 0.86, z0), (d * 1.14 * w, 0.82, z), (d * 1.36 * w, 0.14, zf)], [0.17, 0.15, 0.11]), 0.03)
            s = s.add(ell((d * 1.38 * w, 0.14, zf + 0.04), (0.19, 0.17, 0.22)), 0.04)
        paint = lambda P, N: mix(gold(P, N), LAPIS, soft(0.3, P[:, 1], 0.02))
        return [Blob(s.floor(0), paint, 640, h=0.022)]

    return {
        "corpo": {"pivot": (0, 0.8, -0.3), "blobs": corpo},
        "testa": {"pivot": (0, 1.3, 0.1), "blobs": testa},
        "palpebre": {"pivot": (0, 1.8, 1.0), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 2.55, 0.42), "blobs": extra},
        "alaS": {"pivot": (-0.6, 1.36, -0.62), "blobs": ala(-1)},
        "alaD": {"pivot": (0.6, 1.36, -0.62), "blobs": ala(1)},
        "zampaS": {"pivot": (-0.6, 0.84, -0.33), "blobs": zampe(-1)},
        "zampaD": {"pivot": (0.6, 0.84, -0.33), "blobs": zampe(1)},
    }
