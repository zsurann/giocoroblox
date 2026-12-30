"""CAPTAIN BEAK, il pappagallo pirata (pal_parrot). Tratto unico: enorme cappello da pirata con teschio e piuma."""

import numpy as np

from lib import Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import cheeks, eyes, flat, hide_lids, spot

OSSATURA = "uccello"
MOSSE = {"velocita": 1.1, "extra": 0.2}  # il cappello oscilla poco: non si sfila
RED, RED_D = rgb("FF2E3A"), rgb("C00A45")
TURQ, YEL = rgb("12D9D0"), rgb("FFD21F")
CREAM, GOLD, ORANGE = rgb("FFF3D6"), rgb("FFC31F"), rgb("FF7A0A")
NAVY, WHITE, INK = rgb("3A1F7A"), rgb("FFFFFF"), rgb("22103A")


def skin(P, N):
    return mix(flat(RED)(P, N), RED_D, np.clip((-P[:, 2] - 0.1) / 1.3, 0, 1) * 0.6)


def seg(P, a, b):
    """Distanza nel piano x, y da un segmento."""
    a, b = np.array(a), np.array(b)
    t = np.clip((P[:, :2] - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
    return np.linalg.norm(P[:, :2] - a - t[:, None] * (b - a), axis=1)


def pezzi():
    head = ell((0, 1.98, 0.1), (1.1, 0.93, 0.93))
    for d in (-1, 1):  # guanciotte
        head = head.add(ell((d * 0.55, 1.68, 0.42), (0.52, 0.36, 0.46)), 0.22)

    def head_paint(P, N):
        col = skin(P, N)
        for d in (-1, 1):  # mascherina bianca da ara
            col = spot(col, P, (d * 0.55, 2.0), 0.55, 0.57, CREAM, 0.05, 0.25)
        col = cheeks(col, P, 0.77, 1.58, rx=0.22, ry=0.13)
        return col

    open_eyes, lids = eyes(head, 0.56, 2.09, head_paint, rx=0.33, ry=0.4, iris=("0B4F7A", "18E0D0"))

    def beak_paint(P, N):
        col = mix(YEL, ORANGE, (1.85 - P[:, 1]) / 0.5)
        col = mix(col, INK, soft(1.45, P[:, 1], 0.07))  # punta scura a uncino
        for d in (-1, 1):
            col = mix(col, ORANGE * 0.55, soft(0.04, np.hypot(P[:, 0] - d * 0.11, P[:, 1] - 1.93), 0.02))
        return mix(col, WHITE, soft(0.09, np.hypot(P[:, 0] + 0.08, (P[:, 1] - 1.82) * 1.8), 0.08) * (P[:, 2] > 1.2) * 0.8)

    upper = chain(curve((0, 1.82, 0.9), (0, 1.98, 1.72), (0, 1.3, 1.45), 9), [0.22, 0.25, 0.26, 0.24, 0.21, 0.165, 0.12, 0.075, 0.035])
    lower = chain([(0, 1.52, 0.85), (0, 1.36, 1.12), (0, 1.38, 1.27)], [0.2, 0.14, 0.055])
    testa = [Blob(head, head_paint, 1020, uv=1.4, front=True)] + open_eyes
    testa += [Blob(lower, flat(rgb("D9500A")), 130, h=0.022), Blob(upper, beak_paint, 300, uv=1.4, h=0.022)]

    # cappello da pirata: calotta, falda, fronte rialzata col teschio, piuma
    crown = ell((0, 2.85, -0.02), (0.82, 0.5, 0.68)).add(ell((0, 2.62, 0.02), (1.12, 0.13, 0.95)), 0.18)
    outline = [(-1.42, 0.02), (-0.98, 0.14), (-0.6, 0.55), (-0.26, 0.74), (0, 0.78), (0.26, 0.74), (0.6, 0.55), (0.98, 0.14), (1.42, 0.02), (1.05, -0.14), (0.5, -0.1), (0, -0.14), (-0.5, -0.1), (-1.05, -0.14)]
    A = frame((0, 0.14, 1))
    front = plate((0, 2.66, 0.76), A, outline, 0.17, 0.07)

    def rim(P, N):
        q = (P - V(0, 2.66, 0.76)) @ A.T
        x, y = q[:, 0], q[:, 1]
        P2 = np.stack((x, y, x), 1)
        col = np.tile(NAVY, (len(P), 1))
        d = np.full(len(P), 1e9)
        for a, b in zip(outline[:9], outline[1:9]):  # bordo d'oro in alto
            d = np.minimum(d, seg(P2, a, b))
        col = mix(col, GOLD, soft(0.11, d, 0.02))
        for s in (-1, 1):  # ossa incrociate
            col = mix(col, CREAM, soft(0.052, seg(P2, (-0.3, 0.22 - s * 0.17), (0.3, 0.22 + s * 0.17)), 0.015))
        skull = np.minimum(np.hypot(x / 0.2, (y - 0.36) / 0.18), np.hypot(x / 0.12, (y - 0.19) / 0.11))
        col = mix(col, WHITE, soft(1.0, skull, 0.12))
        for s in (-1, 1):
            col = mix(col, INK, soft(1.0, np.hypot((x - s * 0.08) / 0.055, (y - 0.36) / 0.062), 0.3))
        return col

    def crown_paint(P, N):
        col = np.tile(NAVY, (len(P), 1))
        return mix(col, GOLD, soft(0.055, np.abs(P[:, 1] - 2.79), 0.02))

    def plume(P, N):
        col = mix(TURQ, rgb("B6FFF2"), (P[:, 1] - 3.0) / 0.4)
        return mix(col, rgb("FF4FA8"), (-P[:, 2] - 0.55) / 0.35)

    feather = chain(curve((0.55, 2.85, 0.1), (1.0, 3.72, -0.1), (1.35, 3.05, -0.95), 9), [0.07, 0.15, 0.21, 0.24, 0.23, 0.2, 0.15, 0.09, 0.03])
    extra = [Blob(crown, crown_paint, 280), Blob(front, rim, 320, uv=2.0, h=0.022), Blob(feather, plume, 170, h=0.022)]

    body = ell((0, 0.88, -0.1), (0.72, 0.66, 0.66)).add(ell((0, 1.3, 0), (0.55, 0.42, 0.5)), 0.3)

    def body_paint(P, N):
        col = skin(P, N)
        x, y = P[:, 0], P[:, 1]
        belly = np.hypot(x / 0.55, (y - 0.93) / 0.68)
        cream = np.tile(CREAM, (len(P), 1))
        for row, yy in enumerate((1.14, 0.93, 0.72)):  # piumette a squame
            u = ((x / 0.22 + row * 0.5) % 1 - 0.5) * 0.22
            arc = np.abs(y - (yy + u * u * 6 - 0.05))
            cream = mix(cream, rgb("FFC46B"), soft(0.018, arc, 0.012) * (np.abs(x) < 0.45))
        return np.where(((belly < 1.0) & (P[:, 2] > 0))[:, None], cream, col)

    corpo = [Blob(body, body_paint, 460, uv=1.2)]

    def ala(d):
        root = V(d * 0.55, 1.3, -0.15)
        s = ell(root + V(d * 0.22, 0, 0), (0.34, 0.3, 0.2))
        for end, r in (((1.14, 0.2, -0.45), 0.19), ((1.04, -0.24, -0.45), 0.18), ((0.74, -0.56, -0.42), 0.17)):
            tip = root + V(d * end[0], end[1], end[2])
            s = s.add(chain([root + V(d * 0.2, 0, 0), (root + tip) / 2 + V(d * 0.05, 0.05, 0), tip], [0.2, r, 0.09]), 0.12)

        def paint(P, N):
            r = np.hypot((P[:, 0] - root[0]) * d, P[:, 1] - root[1])
            col = mix(RED, YEL, soft(-0.6, -r, 0.05))
            col = mix(col, TURQ, soft(-0.88, -r, 0.05))
            return mix(col, rgb("2A6BFF"), soft(-1.18, -r, 0.06))

        return [Blob(s, paint, 440, uv=1.2, h=0.024)]

    coda = []
    for end, col, tip, r in (((0, 0.22, -2.0), RED, rgb("2A6BFF"), 0.22), ((-0.55, 0.45, -1.72), TURQ, rgb("2A6BFF"), 0.17), ((0.55, 0.45, -1.72), TURQ, rgb("2A6BFF"), 0.17)):
        path = curve((end[0] * 0.2, 0.82, -0.45), (end[0] * 0.6, 0.32, -1.1), end, 7)
        paint = lambda P, N, col=col, tip=tip: mix(col, tip, (-P[:, 2] - 1.35) / 0.35)
        coda.append(Blob(chain(path, [0.2, 0.22, r + 0.01, r, r * 0.9, r * 0.65, 0.05]), paint, 150, h=0.024))

    def zampa(d):
        x = d * 0.36
        s = chain([(x, 0.55, 0.0), (x, 0.13, 0.08)], [0.14, 0.12])
        for dx, dz in ((-0.2, 0.42), (0.02, 0.5), (0.24, 0.4)):
            s = s.add(chain([(x, 0.12, 0.08), (x + d * dx, 0.09, 0.08 + dz)], [0.12, 0.085]), 0.06)
        s = s.add(chain([(x, 0.12, 0.08), (x, 0.09, -0.22)], [0.11, 0.08]), 0.05)
        return [Blob(s.floor(0), lambda P, N: mix(ORANGE, GOLD, P[:, 1] / 0.3), 260, h=0.022)]

    return {
        "corpo": {"pivot": (0, 0.6, -0.05), "blobs": corpo},
        "testa": {"pivot": (0, 1.38, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.08, 0.8), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 2.7, 0.0), "blobs": extra},
        "alaS": {"pivot": (-0.6, 1.3, -0.15), "blobs": ala(-1)},
        "alaD": {"pivot": (0.6, 1.3, -0.15), "blobs": ala(1)},
        "coda": {"pivot": (0, 0.82, -0.5), "blobs": coda},
        "zampaS": {"pivot": (-0.34, 0.5, 0.0), "blobs": zampa(-1)},
        "zampaD": {"pivot": (0.34, 0.5, 0.0), "blobs": zampa(1)},
    }
