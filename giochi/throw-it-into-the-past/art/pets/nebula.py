"""NEBULA, il cucciolo di balena stellare (pal_nebula). Ossatura galleggiante; tratto unico: sfiata uno spruzzo di luce con una stella."""

import numpy as np

from lib import INK, Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import GOLD, cheeks, eyes, flat, glow, hide_lids, mouth

OSSATURA = "galleggiante"
MOSSE = {"velocita": 0.85, "peso": 1.0, "coda": "x"}
SKIN, SKIN_D, SKIN_L = rgb("7048F5"), rgb("3E1FB8"), rgb("9B7BFF")
BELLY, BELLY_D = rgb("A5F6FF"), rgb("3FC8F0")
rnd = np.random.default_rng(7)
STARS = rnd.normal(size=(70, 3))
STARS = STARS / np.linalg.norm(STARS, axis=1, keepdims=True) * (1.58, 1.36, 1.5) + (0, 1.36, 0.55)  # sulla pelle della testa
STARS = STARS[(STARS[:, 1] > 1.5) & ~((STARS[:, 2] > 0.9) & (STARS[:, 1] < 2.45))]


def star4(x, y, r):
    return (np.abs(x) / r) ** 0.6 + (np.abs(y) / r) ** 0.6


def skin(P, N):
    col = mix(np.tile(SKIN, (len(P), 1)), SKIN_D, (P[:, 1] - 2.0) / 0.9 * 0.6)
    for c, r, hue in (((-1.0, 2.2, -0.3), 0.8, "D94BE8"), ((0.9, 1.9, -0.9), 0.9, "2FA8FF"), ((0.3, 2.6, 0.2), 0.6, "D94BE8")):  # nebulose
        col = mix(col, rgb(hue), np.clip(1 - np.linalg.norm(P - V(*c), axis=1) / r, 0, 1) * 0.85)
    for i, s in enumerate(STARS):  # stelline a quattro punte, stese sulla pelle
        n = (s - (0, 1.36, 0.55)) / np.square((1.58, 1.36, 1.5))
        A = frame(n)
        q = (P - s) @ A.T
        r = 0.13 + 0.05 * (i % 3)
        mask = soft(1.0, star4(q[:, 0], q[:, 1], r), 0.2) * (np.abs(q[:, 2]) < 0.25)
        dot = soft(1.0, np.linalg.norm(P - s - A[0] * 0.2 - A[1] * 0.12, axis=1) / 0.035, 0.4)
        col = mix(col, rgb("FFFFFF") if i % 3 else rgb("FFE45C"), np.maximum(mask if i % 2 == 0 else 0 * mask, dot * 0.9))
    return col


def body_paint(P, N):
    col = skin(P, N)
    line = 0.92 + 0.12 * np.sin(np.abs(P[:, 0]) * 3.2 - 0.6) * soft(1.3, np.abs(P[:, 0]), 0.3) - 0.1 * np.clip(-P[:, 2], 0, 2)
    belly = soft(line, P[:, 1], 0.03)
    grooves = soft(0.12, np.abs((P[:, 0] / 0.3) % 1 - 0.5), 0.08) * soft(line - 0.22, P[:, 1], 0.06)
    col = mix(col, BELLY, belly)
    col = mix(col, BELLY_D, grooves * 0.9)
    return mix(col, rgb("FFFFFF"), soft(0.035, np.abs(P[:, 1] - line - 0.02), 0.02) * 0.7)


def pezzi():
    head = ell((0, 1.36, 0.55), (1.58, 1.36, 1.5))

    def head_paint(P, N):
        col = body_paint(P, N)
        f = P[:, 2] > 1.2
        col = mix(col, rgb("FFD93B"), soft(1.0, star4(P[:, 0], P[:, 1] - 2.38, 0.3), 0.12) * f)
        col = mix(col, rgb("FFFFFF"), soft(1.0, star4(P[:, 0], P[:, 1] - 2.38, 0.13), 0.15) * f)
        col = cheeks(col, P, 1.14, 1.08, rx=0.26, ry=0.16, front=1.0)
        return mouth(col, P, 1.12, w=0.46, depth=0.27, fang=False, front=1.3)

    occhi, lids = eyes(head, 0.69, 1.68, head_paint, rx=0.46, ry=0.54, start_z=0.6, iris=("123A9E", "2FD8FF"), forward=0.35)
    testa = [Blob(head, head_paint, 1300, uv=1.6, front=True)] + occhi

    body = chain([(0, 1.35, 0.1), (0, 1.22, -1.05), (0, 1.4, -1.85)], [1.22, 0.72, 0.36])
    corpo = [Blob(body, body_paint, 700)]

    path = curve((0, 1.36, -1.7), (0, 1.5, -2.8), (0, 2.45, -2.85), 8)
    fluke = [(0, -0.12), (0.45, -0.02), (1.05, 0.22), (1.35, 0.85), (0.72, 0.7), (0.25, 0.82), (0, 0.45), (-0.25, 0.82), (-0.72, 0.7), (-1.35, 0.85), (-1.05, 0.22), (-0.45, -0.02)]
    o = V(0, 2.38, -2.85)
    fluke_paint = lambda P, N: mix(skin(P, N), rgb("FF6BD6"), (np.hypot(P[:, 0], P[:, 1] - 2.4) - 0.45) / 0.75)
    coda = [
        Blob(chain(path, np.linspace(0.42, 0.17, len(path))), body_paint, 300),
        Blob(plate(o, frame((0, 0.45, 1)), np.array(fluke), 0.2, 0.08), fluke_paint, 320, line=0.042, h=0.024),
    ]

    def pinna(d):
        a = V(d, -0.34, -0.22) / np.linalg.norm((1, 0.34, 0.22))
        up = V(d * 0.34, 1, 0.05)
        up -= a * (up @ a)
        up /= np.linalg.norm(up)
        A = np.array((a, up, np.cross(a, up)))
        c = V(d * 1.82, 0.78, 0.2)
        s = ell(c, (0.68, 0.15, 0.4), A).floor(0.0)
        paint = lambda P, N: mix(skin(P, N), rgb("FF6BD6"), ((P - c) @ a + 0.1) / 0.55)
        return [Blob(s, paint, 240, h=0.024)]

    # spruzzo: un getto che si apre in due riccioli di gocce e regge una stella
    jet = chain([(0, 2.55, 0.5), (0, 2.92, 0.5)], [0.24, 0.1])
    for d in (-1, 1):
        jet = jet.add(chain(curve((0, 2.75, 0.5), (d * 0.3, 3.3, 0.5), (d * 0.6, 3.0, 0.5), 8), np.linspace(0.1, 0.045, 8)), 0.05)
        jet = jet.add(ell((d * 0.62, 2.94, 0.5), (0.13, 0.16, 0.12)), 0.04)
    st = [((0.36 if i % 2 == 0 else 0.17) * np.sin(i * np.pi / 5), (0.36 if i % 2 == 0 else 0.17) * np.cos(i * np.pi / 5)) for i in range(10)]
    jet = jet.add(chain([(0, 2.8, 0.5), (0, 3.1, 0.5)], [0.07, 0.07]), 0.03)
    extra = [glow(jet, rgb("35DFFF"), 340), glow(plate((0, 3.16, 0.54), frame((0, 0, 1)), np.array(st), 0.18, 0.04), rgb("FFD21E"), 260, h=0.012)]
    for b in extra:
        b.line = 0.035

    return {
        "corpo": {"pivot": (0, 1.3, -0.2), "blobs": corpo},
        "testa": {"pivot": (0, 1.3, -0.2), "blobs": testa},
        "palpebre": {"pivot": (0, 1.66, 1.9), "blobs": lids, "hide": hide_lids(lids, head)},
        "pinnaS": {"pivot": (-1.3, 0.95, 0.35), "parent": "testa", "blobs": pinna(-1)},
        "pinnaD": {"pivot": (1.3, 0.95, 0.35), "parent": "testa", "blobs": pinna(1)},
        "coda": {"pivot": (0, 1.35, -1.6), "blobs": coda},
        "extra": {"pivot": (0, 2.65, 0.5), "blobs": extra, "neon": True},
    }
