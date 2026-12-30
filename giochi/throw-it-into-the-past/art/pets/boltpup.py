"""BOLT, il cagnolino robot. Ossatura quadrupede (a balzi); tratto unico: faccia-schermo e coda a fulmine."""

import numpy as np

from lib import INK, Blob, S, V, chain, ell, frame, mix, plate, rgb, soft
from parts import WHITE, eyes, flat, glow, hide_lids, mouth

OSSATURA = "quadrupede"
MOSSE = {"velocita": 1.1, "andatura": "balzo", "extra": 0.8}
BLUE, BLUE_D, SHELL = rgb("1F7BFF"), rgb("1450D0"), rgb("F2F8FF")
YELLOW, ORANGE, GREEN, CYAN = rgb("FFD21F"), rgb("FF8A0C"), rgb("4DFF7A"), rgb("39E6FF")
SCREEN = rgb("141046")


def rbox(c, half, r):
    """Scatola dagli spigoli tondi."""
    c, half = V(*c), V(*half)

    def f(p):
        q = np.abs(p - c) - (half - r)
        return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0) - r

    return S(f, c - half, c + half)


def screen_d(P):
    """<1 dentro lo schermo della faccia (visto di fronte)."""
    return ((np.abs(P[:, 0]) / 0.93) ** 4 + (np.abs(P[:, 1] - 2.18) / 0.6) ** 4) ** 0.25


def pezzi():
    head = rbox((0, 2.08, 0.16), (1.1, 0.8, 0.74), 0.46)
    muzzle = ell((0, 1.66, 0.94), (0.46, 0.29, 0.34))
    head = head.add(muzzle, 0.05)

    def head_paint(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        front = z > 0.45
        col = np.tile(SHELL, (len(P), 1))
        col = mix(col, BLUE, soft(2.55, y, 0.02) * (1 - soft(2.83, y, 0.02) * 0) * (1 - front * soft(1.14, screen_d(P), 0.02)))  # calotta blu
        col = mix(col, BLUE, soft(-0.3, z, 0.03))
        col = mix(col, CYAN, soft(1.11, screen_d(P), 0.015) * front)  # cornice
        dark = mix(np.tile(SCREEN, (len(P), 1)), rgb("2C2488"), (y - 1.9) / 0.9)
        dark = mix(dark, rgb("4A45B8"), soft(0.05, np.abs(x + (y - 2.6) * 0.8 + 0.55), 0.02) * (y > 2.4) * 0.8)  # riflesso
        col = mix(col, dark, soft(1.03, screen_d(P), 0.012) * front)
        m = (muzzle(P) < 0.035) & (z > 0.8)
        col = np.where(m[:, None], WHITE, col)
        for d in (-1, 1):  # LED sulle guance
            for k in (0, 1):
                col = mix(col, rgb("FF5CA8"), soft(1.0, np.hypot((x - d * (0.66 + k * 0.13)) / 0.045, (y - 1.74) / 0.075), 0.25) * front * ~m)
        return mouth(col, P, 1.62, w=0.22, depth=0.17, fang=False, front=1.0)

    open_eyes, lids = eyes(head, 0.45, 2.2, head_paint, rx=0.31, ry=0.37, start_z=0.3, iris=("046B45", "3DFF8A"), forward=0.6)
    for b, d in zip(lids, (-1, 1)):  # occhi chiusi = due ^ verdi accese sullo schermo
        def paint(P, N, b=b):
            q = (P - b.c) @ b.A.T
            a, v = q[:, 0] / 0.31, q[:, 1] / 0.37
            col = head_paint(P, N)
            return mix(col, GREEN, soft(0.13, np.abs(v - (0.12 - 0.6 * a * a)), 0.05) * soft(0.8, np.abs(a), 0.06))

        b.paint, b.shade = paint, False
    testa = [Blob(head, head_paint, 1150, uv=1.5, front=True)] + open_eyes
    testa.append(Blob(ell((0, 1.82, 1.26), (0.15, 0.1, 0.09)), lambda P, N: mix(np.tile(INK, (len(P), 1)), WHITE, soft(0.04, np.hypot(P[:, 0] + 0.05, P[:, 1] - 1.86), 0.02)), 50, line=0, h=0.014, ao=False))
    testa.append(Blob(ell((0.05, 1.43, 1.14), (0.12, 0.16, 0.06)), lambda P, N: mix(np.tile(rgb("FF5C9E"), (len(P), 1)), rgb("C81E6E"), soft(0.012, np.abs(P[:, 0] - 0.05), 0.01)), 50, line=0.022, h=0.014))

    # orecchie flosce gialle col perno a disco
    for d in (-1, 1):
        a = np.radians(d * 14)
        axes = np.array(((np.cos(a), np.sin(a), 0), (-np.sin(a), np.cos(a), 0), (0, 0, 1)))
        ear = ell((d * 1.31, 1.98, 0.08), (0.2, 0.66, 0.4), axes)
        testa.append(Blob(ear, lambda P, N: mix(np.tile(YELLOW, (len(P), 1)), ORANGE, soft(1.62, P[:, 1], 0.03)), 180, h=0.022))
        testa.append(Blob(ell((d * 1.33, 2.46, 0.1), (0.2, 0.22, 0.22)), lambda P, N: mix(np.tile(BLUE, (len(P), 1)), CYAN, soft(0.1, np.hypot(P[:, 1] - 2.46, P[:, 2] - 0.1), 0.02)), 70, h=0.018))

    antenna = [
        Blob(chain([(0, 2.76, 0.1), (0, 3.1, 0.08)], [0.07, 0.055]), flat(rgb("9FB4E8")), 40, line=0.028, h=0.016),
        Blob(ell((0, 2.86, 0.1), (0.2, 0.1, 0.2)), flat(YELLOW), 50, line=0.028, h=0.016),
        glow(ell((0, 3.22, 0.08), (0.18, 0.18, 0.18)), GREEN, 110, 0.016),
    ]

    body = rbox((0, 1.02, -0.36), (0.58, 0.5, 0.68), 0.3).add(chain([(0, 1.3, -0.1), (0, 1.5, 0.05)], [0.3, 0.28]), 0.1)

    def body_paint(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        col = np.tile(BLUE, (len(P), 1))
        col = mix(col, SHELL, soft(1.0, np.hypot(x / 0.44, (y - 1.0) / 0.4), 0.05) * (z > 0))
        bolt = [(0.03, 1.33), (-0.19, 0.98), (-0.02, 0.98), (-0.09, 0.68), (0.2, 1.07), (0.03, 1.07), (0.13, 1.33)]
        inside = np.zeros(len(P), bool)
        for (ax, ay), (bx, by) in zip(bolt, bolt[1:] + bolt[:1]):
            cross = ((y >= ay) != (y >= by)) & (x < ax + (y - ay) / (by - ay + 1e-9) * (bx - ax))
            inside ^= cross
        col = mix(col, ORANGE, (inside & (z > 0)) * 1.0)
        for k in (-1, 0, 1):  # luci sul dorso
            col = mix(col, GREEN, soft(1.0, np.hypot((z + 0.42 - k * 0.27) / 0.09, x / 0.09), 0.2) * (y > 1.35))
        return mix(col, CYAN, soft(0.03, np.abs(y - 0.72), 0.015) * ((z <= 0) | (np.abs(x) > 0.45)))

    corpo = [Blob(body, body_paint, 520, uv=1.3)]

    # coda a fulmine
    zig = [(-0.12, -0.1), (0.78, 0.5), (0.5, 0.68), (1.2, 1.18), (0.94, 1.36), (1.86, 2.16), (0.36, 1.52), (0.66, 1.3), (-0.02, 0.88), (0.3, 0.66), (-0.26, 0.14)]
    bolt_ = plate((0.08, 1.02, -1.02), frame((0.5, 0, 1)), np.array(zig) * (1.3, 1.02), 0.26, 0.08)
    coda = [Blob(bolt_, lambda P, N: mix(ORANGE, mix(YELLOW, WHITE, (P[:, 1] - 2.85) / 0.7), (P[:, 1] - 1.1) / 0.9), 340, h=0.026, ao=False)]

    pieces = {
        "corpo": {"pivot": (0, 1.0, -0.35), "blobs": corpo},
        "testa": {"pivot": (0, 1.45, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.2, 0.95), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 2.82, 0.1), "blobs": antenna},
        "coda": {"pivot": (0, 1.08, -1.0), "blobs": coda},
    }

    def joint(P, N):
        col = mix(np.tile(SHELL, (len(P), 1)), BLUE_D, soft(-0.45, -P[:, 1], 0.02))
        return mix(col, YELLOW, soft(0.04, np.abs(P[:, 1] - 0.3), 0.015))

    for d, side in ((-1, "S"), (1, "D")):
        for z, end in ((0.14, "A"), (-0.78, "P")):
            boot = rbox((d * 0.45, 0.2, z + 0.1), (0.25, 0.2, 0.31), 0.15).add(chain([(d * 0.43, 0.9, z), (d * 0.45, 0.3, z + 0.03)], [0.15, 0.15]), 0.04)
            boot = boot.add(ell((d * 0.45, 0.5, z + 0.02), (0.2, 0.09, 0.2)), 0.02)
            pieces[f"zampa{end}{side}"] = {"pivot": (d * 0.42, 0.8, z), "blobs": [Blob(boot.floor(0), joint, 190, h=0.022)]}
    return pieces
