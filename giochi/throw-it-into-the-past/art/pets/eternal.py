"""ETERNITY, il cigno del tempo (pal_eternal), il piu' raro. Tratto unico: l'aureola-orologio e le ali d'aurora."""

import numpy as np

from lib import Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import cheeks, eyes, flat, hide_lids, spot

OSSATURA = "uccello"
MOSSE = {"velocita": 0.85, "peso": 1.2, "extra": 0.12, "ampiezza": 0.9}
SNOW, LILAC = rgb("FFFFFF"), rgb("C3B2FF")
CYAN, PINK, VIOLET = rgb("1FE6FF"), rgb("FF4FB8"), rgb("8B45FF")
GOLD, GOLD_D, LIGHT = rgb("FFC81F"), rgb("F2850A"), rgb("FFF3A8")
NAVY, INK = rgb("2A1670"), rgb("22103A")


def skin(P, N):
    """Bianco perla: ombre lilla verso il basso e il dietro."""
    return mix(flat(SNOW)(P, N), LILAC, np.clip((0.95 - P[:, 1]) / 0.8, 0, 1) * 0.6 + np.clip((-P[:, 2] - 0.3) / 1.2, 0, 1) * 0.6)


def gold(P, N):
    return mix(GOLD_D, GOLD, (P[:, 1] - 0.3) / 1.0)


def star(col, P, x, y, r, color, where=True):
    """Stellina a quattro punte dipinta."""
    u, v = np.abs(P[:, 0] - x) / r, np.abs(P[:, 1] - y) / r
    return mix(col, color, soft(1.0, np.sqrt(u) + np.sqrt(v), 0.16) * where)


def gem(center, r, color, tris=44):
    c = V(*center)
    paint = lambda P, N: mix(color, SNOW, soft(0.45, np.hypot(P[:, 0] - c[0] + r * 0.3, P[:, 1] - c[1] - r * 0.35) / r, 0.2))
    A = frame((0, 0, 1))
    return Blob(plate(c, A, [(0, -r * 1.3), (r, 0), (0, r * 1.3), (-r, 0)], r * 1.1, r * 0.3), paint, tris, line=0.025, h=0.016, ao=False)


def pezzi():
    head = ell((0, 2.42, 0.64), (0.9, 0.76, 0.74))
    for d in (-1, 1):
        head = head.add(ell((d * 0.45, 2.14, 0.88), (0.42, 0.3, 0.4)), 0.18)

    def head_paint(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        col = skin(P, N)
        col = mix(col, rgb("BDF6FF"), np.clip((y - 2.82) / 0.35, 0, 1))
        mask = np.hypot(x / 0.3, (y - 2.14) / 0.17)
        col = mix(col, NAVY, soft(1.0, mask, 0.12) * (z > 0.9))  # mascherina da cigno
        col = cheeks(col, P, 0.62, 2.14, rx=0.22, ry=0.13)
        col = star(col, P, 0, 2.9, 0.19, GOLD, z > 0.8)
        return col

    open_eyes, lids = eyes(head, 0.43, 2.48, head_paint, rx=0.3, ry=0.37, iris=("2A23B8", "22E6FF"))

    def beak_paint(P, N):
        col = mix(GOLD, rgb("FF7A00"), (2.18 - P[:, 1]) / 0.25)
        col = mix(col, LIGHT, soft(0.06, np.abs(P[:, 0]), 0.05) * (N[:, 1] > 0.4))
        col = mix(col, INK, soft(1.83, P[:, 1], 0.05))
        return mix(col, INK, soft(0.018, np.abs(P[:, 1] - (2.05 - (P[:, 2] - 1.3) * 0.42)), 0.01) * (P[:, 2] > 1.32))

    beak = chain([(0, 2.17, 1.2), (0, 2.11, 1.54), (0, 1.96, 1.77), (0, 1.8, 1.84)], [0.23, 0.18, 0.11, 0.035])
    testa = [Blob(head, head_paint, 850, uv=1.4, front=True)] + open_eyes + [Blob(beak, beak_paint, 220, uv=1.6, h=0.022)]
    for path, r, tip in (  # ciuffo: tre piume d'oro arricciate
        (curve((0, 3.07, 0.62), (0, 3.66, 0.64), (0, 3.52, 0.02), 8), 0.14, CYAN),
        (curve((-0.22, 3.02, 0.58), (-0.66, 3.44, 0.5), (-0.8, 3.14, 0.06), 8), 0.11, PINK),
        (curve((0.22, 3.02, 0.58), (0.66, 3.44, 0.5), (0.8, 3.14, 0.06), 8), 0.11, PINK),
    ):
        end = V(*path[-1])
        paint = lambda P, N, end=end, tip=tip: mix(GOLD, tip, soft(0.4, np.linalg.norm(P - end, axis=1), 0.12))
        testa.append(Blob(chain(path, [r * 0.55, r * 0.7, r * 0.95, r * 1.15, r * 1.12, r * 0.85, r * 0.48, r * 0.08]), paint, 80, h=0.022))

    body = ell((0, 0.86, -0.22), (0.9, 0.66, 1.05))
    body = body.add(chain(curve((0, 0.95, 0.3), (0, 1.3, 1.08), (0, 2.18, 0.58), 9), [0.48, 0.42, 0.36, 0.31, 0.28, 0.27, 0.27, 0.28, 0.3]), 0.24)

    def body_paint(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        col = skin(P, N)
        col = mix(col, GOLD, soft(0.085, np.abs(y - (1.55 - 0.9 * (0.12 - x * x))), 0.02) * (z > 0.3))  # collare
        for row, yy in enumerate((1.05, 0.82, 0.59)):  # piumette
            u = ((x / 0.3 + row * 0.5) % 1 - 0.5) * 0.3
            col = mix(col, LILAC, soft(0.022, np.abs(y - (yy + u * u * 4 - 0.07)), 0.014) * (np.abs(x) < 0.6) * (z > 0.2))
        for sx, sy, r, c in ((-0.62, 0.95, 0.16, CYAN), (0.66, 0.72, 0.13, PINK), (0.55, 1.15, 0.09, VIOLET)):
            col = star(col, P, sx, sy, r, c)
        return col

    corpo = [Blob(body, body_paint, 590, uv=1.2), gem((0, 1.26, 1.04), 0.16, CYAN, 70)]

    # aureola-orologio: anello d'oro con dodici gemme, neon
    hc, R = V(0, 2.0, -0.72), 1.42
    ang = np.linspace(0, 2 * np.pi, 40)
    ring = hc + np.stack((R * np.sin(ang), R * np.cos(ang), 0 * ang), 1)

    def neon(color):
        return lambda P, N: mix(color, SNOW, np.clip(N[:, 1], 0, 1) * 0.35)

    hoop = chain(ring, [0.095] * 40)
    halo = [Blob(hoop, neon(GOLD), 640, line=0, h=0.02, ao=False, shade=False)]
    for i in range(12):
        a = i * np.pi / 6
        if 3 < i < 9 and i != 6:
            continue  # le ore nascoste dal corpo
        big = i % 3 == 0
        r = 0.16 if big else 0.11
        c = hc + V(np.sin(a), np.cos(a), 0) * R
        halo.append(Blob(ell(c, (r, r, 0.12)), neon(LIGHT if i == 0 else (CYAN if big else PINK)), 64 if big else 44, line=0, h=0.016, ao=False, shade=False))
    halo.append(Blob(chain([hc + V(0, R, 0), hc + V(0, R + 0.2, 0)], [0.07, 0.015]), neon(LIGHT), 30, line=0, h=0.014, ao=False, shade=False))

    def ala(d):
        root = V(d * 0.72, 1.12, -0.3)
        s = ell(root + V(d * 0.2, 0.05, 0), (0.42, 0.34, 0.18))
        ends = ((0.95, 1.5, -0.18), (1.45, 0.98, -0.24), (1.62, 0.4, -0.3), (1.42, -0.12, -0.32), (0.98, -0.46, -0.3))
        lines = []
        for i, end in enumerate(ends):
            tip = root + V(d * end[0], end[1], end[2])
            mid = root + (tip - root) * 0.55 + V(d * -0.04, 0.12, 0)
            s = s.add(chain(curve(root + V(d * 0.15, 0, 0), mid, tip, 6), [0.2, 0.22, 0.23, 0.21, 0.15, 0.035]), 0.06)
            lines.append((root[:2], tip[:2]))

        def paint(P, N):
            r = np.hypot((P[:, 0] - root[0]) * d, P[:, 1] - root[1])
            col = mix(SNOW, CYAN, (r - 0.55) / 0.35)
            col = mix(col, VIOLET, (r - 1.05) / 0.3)
            col = mix(col, PINK, (r - 1.4) / 0.25)
            for a, b in lines:  # calami d'oro
                t = np.clip((P[:, :2] - a) @ (b - a) / ((b - a) @ (b - a)), 0, 0.72)
                col = mix(col, GOLD, soft(0.027, np.linalg.norm(P[:, :2] - a - t[:, None] * (b - a), axis=1), 0.014))
            for x, y, sr in ((1.08, 0.72, 0.15), (1.2, 0.18, 0.11), (0.7, 1.0, 0.09)):
                col = star(col, P, root[0] + d * x, root[1] + y, sr, SNOW)
            return col

        clock = V(d * 0.98, 1.2, -0.16)

        def dial(P, N):
            x, y = P[:, 0] - clock[0], P[:, 1] - clock[1]
            r = np.hypot(x, y)
            col = mix(np.tile(LIGHT, (len(P), 1)), GOLD, soft(-0.21, -r, 0.02))
            a = np.arctan2(y, x)
            col = mix(col, NAVY, soft(0.1, np.abs((a / (np.pi / 2)) % 1 - 0.5) * -1 + 0.5, 0.05) * (r > 0.13) * (r < 0.2))
            for ex, ey in ((0.0, 0.16), (0.11, -0.04)):
                t = np.clip((x * ex + y * ey) / (ex * ex + ey * ey), 0, 1)
                col = mix(col, NAVY, soft(0.025, np.hypot(x - t * ex, y - t * ey), 0.012))
            return col

        return [Blob(s, paint, 500, uv=1.3, h=0.022), Blob(ell(clock, (0.3, 0.3, 0.13)), dial, 100, uv=2.2, h=0.018)]

    coda = []
    for end, r, tip, mid in (((0, 1.95, -2.05), 0.27, PINK, (0, 0.95, -1.95)), ((-0.72, 1.55, -1.8), 0.21, CYAN, (-0.5, 0.85, -1.75)), ((0.72, 1.55, -1.8), 0.21, CYAN, (0.5, 0.85, -1.75))):
        path = curve((end[0] * 0.2, 0.9, -0.95), mid, end, 8)
        paint = lambda P, N, tip=tip: mix(mix(SNOW, VIOLET, (P[:, 1] - 0.95) / 0.45), tip, (P[:, 1] - 1.35) / 0.4)
        coda.append(Blob(chain(path, [0.22, r, r + 0.02, r, r * 0.9, r * 0.75, r * 0.5, 0.04]), paint, 150, h=0.024))

    def zampa(d):
        x = d * 0.42
        s = chain([(x, 0.55, 0.05), (x, 0.12, 0.3)], [0.15, 0.11])
        for dx in (-0.22, 0.02, 0.26):
            s = s.add(chain([(x, 0.1, 0.3), (x + d * dx, 0.08, 0.82 - abs(dx) * 0.3)], [0.11, 0.085]), 0.13)
        return [Blob(s.floor(0), lambda P, N: mix(rgb("FF7A00"), GOLD, P[:, 1] / 0.25), 200, h=0.02)]

    return {
        "corpo": {"pivot": (0, 0.7, -0.1), "blobs": corpo},
        "testa": {"pivot": (0, 2.0, 0.6), "blobs": testa},
        "palpebre": {"pivot": (0, 2.48, 1.2), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": tuple(hc), "blobs": halo, "parent": "corpo", "neon": True},
        "alaS": {"pivot": (-0.76, 1.12, -0.3), "blobs": ala(-1)},
        "alaD": {"pivot": (0.76, 1.12, -0.3), "blobs": ala(1)},
        "coda": {"pivot": (0, 0.9, -0.95), "blobs": coda},
        "zampaS": {"pivot": (-0.42, 0.5, 0.05), "blobs": zampa(-1)},
        "zampaD": {"pivot": (0.42, 0.5, 0.05), "blobs": zampa(1)},
    }
