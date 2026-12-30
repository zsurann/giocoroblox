"""CHOMP, il raptor appena nato. Ossatura corsa; tratto unico: corre ancora dentro il guscio, con la cresta di piume arancio."""

import numpy as np

from lib import INK, Blob, S, V, chain, curve, ell, mix, rgb, soft
from parts import IVORY, WHITE, arm, cheeks, claws, eyes, flat, hide_lids, spike

OSSATURA = "corsa"
MOSSE = {"velocita": 1.15, "peso": 0.9}
GREEN, GREEN_D, TEAL, LIME = rgb("3FE06A"), rgb("17A85C"), rgb("0C8F8A"), rgb("D8FF8A")
ORANGE, ORANGE_D = rgb("FF7A1F"), rgb("E8350C")


def skin(P, N):
    col = mix(np.tile(GREEN, (len(P), 1)), GREEN_D, np.clip((-P[:, 2] - 0.15) / 1.2, 0, 1) * 0.7)
    return col


def pezzi():
    head = ell((0, 2.34, 0.14), (0.98, 0.82, 0.84))
    head = head.add(ell((0, 2.03, 0.86), (0.66, 0.4, 0.66)), 0.36)  # musone lungo
    head = head.add(ell((0, 1.86, 0.66), (0.6, 0.28, 0.6)), 0.14)
    head = head.add(chain([(0, 1.95, 0.0), (0, 1.55, -0.05)], [0.4, 0.34]), 0.15)

    def head_paint(P, N):
        col = skin(P, N)
        x, y, z = P[:, 0], P[:, 1], P[:, 2]
        front = z > 0.45
        lip = 1.93 + 0.2 * np.clip((1.45 - z) / 0.95, 0, 1) + 0.03 * np.abs(x)
        col = mix(col, LIME, soft(lip, y, 0.02) * (z > 0.15) * soft(-1.7, -y, 0.04))  # mascella chiara
        for d in (-1, 1):
            for px, py, pz, r in ((0.82, 2.62, 0.15, 0.13), (0.9, 2.4, -0.15, 0.1), (0.62, 2.9, -0.15, 0.11)):
                col = mix(col, TEAL, soft(r, np.linalg.norm(P - V(d * px, py, pz), axis=1), 0.03))
        col = cheeks(col, P, 0.74, 2.1, 0.19, 0.11, front=0.45)
        for d in (-1, 1):
            col = mix(col, INK, soft(1.0, np.hypot((x - d * 0.19) / 0.06, (y - 2.23) / 0.043), 0.3) * (z > 1.2))
        # ghigno largo coi denti
        m = (z > 0.5) & (y > 1.6) & (y < 2.3)
        col = mix(col, INK, soft(0.028, np.abs(y - lip), 0.012) * m)
        tooth = np.abs((x / 0.21) % 1 - 0.5) * 0.21
        col = np.where((m & (z > 0.95) & (y < lip - 0.02) & (y > lip - 0.15 + tooth * 1.5))[:, None], WHITE, col)
        return col

    open_eyes, lids = eyes(head, 0.49, 2.61, head_paint, rx=0.31, ry=0.38, start_z=0.3, iris=("7A2E00", "FFB000"))
    testa = [Blob(head, head_paint, 1150, uv=1.5, front=True)] + open_eyes
    for y, z, tall, back, r in ((2.99, 0.45, 0.45, 0.02, 0.2), (3.08, 0.04, 0.55, 0.28, 0.24), (2.96, -0.38, 0.44, 0.55, 0.22), (2.62, -0.64, 0.24, 0.6, 0.18)):  # cresta di piume
        testa.append(spike((0, y - 0.16, z), (0, y + tall, z - back), r, ORANGE, ORANGE_D, lean=(0, 0.16, 0.12), tris=90))
    for d in (-1, 1):
        testa.append(spike((d * 0.24, 2.98, 0.12), (d * 0.52, 3.2, -0.2), 0.11, rgb("FFC31F"), ORANGE, lean=(0, 0.08, 0.05), tris=50))

    # busto e guscio d'uovo a coppa col bordo rotto
    body = ell((0, 1.42, -0.02), (0.56, 0.6, 0.52)).add(ell((0, 0.98, -0.1), (0.62, 0.5, 0.62)), 0.25)

    def body_paint(P, N):
        col = skin(P, N)
        chest = soft(1.0, np.hypot(P[:, 0] / 0.4, (P[:, 1] - 1.35) / 0.5), 0.06) * (P[:, 2] > 0.1)
        ribs = soft(0.018, np.abs((P[:, 1] / 0.15) % 1 - 0.5) * 0.15, 0.012)
        return mix(col, mix(np.tile(LIME, (len(P), 1)), rgb("9BE04A"), ribs), chest)

    center, outer, inner = V(0, 1.05, -0.08), ell((0, 1.05, -0.08), (0.9, 0.74, 0.86)), ell((0, 1.42, -0.08), (0.72, 0.48, 0.68))  # conca bassa: regge la versione lontana

    def rim(p):
        a = np.arctan2(p[:, 0], p[:, 2] - center[2]) / (2 * np.pi) * 8
        return 1.2 + 0.34 * np.abs(a % 1 - 0.5) - 0.02

    shell = S(lambda p: np.maximum.reduce((outer(p), -inner(p), (p[:, 1] - rim(p)) * 0.6)), outer.lo, outer.hi)

    def shell_paint(P, N):
        col = mix(np.tile(rgb("FFF6DC"), (len(P), 1)), rgb("FFD58A"), (0.95 - P[:, 1]) / 0.6)
        for px, py, pz, r in ((0.55, 0.75, 0.6, 0.15), (-0.75, 1.02, 0.3, 0.13), (-0.3, 0.6, 0.66, 0.09), (0.85, 1.1, -0.2, 0.11), (0.1, 0.9, -0.93, 0.18), (-0.6, 0.65, -0.6, 0.12)):
            col = mix(col, rgb("2FD6C0"), soft(r, np.linalg.norm(P - V(px, py, pz), axis=1), 0.025))
        inside = ((P - center) * N).sum(1) < 0
        return mix(col, rgb("D99A62"), inside * 0.8)

    corpo = [Blob(body, body_paint, 480, uv=1.2), Blob(shell, shell_paint, 760, uv=1.3, h=0.022)]

    path = np.concatenate((curve((0, 0.92, -0.6), (0, 0.55, -1.5), (0.45, 0.85, -1.6), 8), curve((0.45, 0.85, -1.6), (1.15, 1.2, -1.7), (1.22, 1.85, -1.35), 7)[1:]))
    coda = [Blob(chain(path, np.linspace(0.33, 0.07, len(path))), lambda P, N: mix(skin(P, N), TEAL, soft(0.2, np.abs((np.linalg.norm(P - V(0, 0.92, -0.6), axis=1) / 0.36) % 1 - 0.5), 0.1)), 300)]
    for tip, r in (((1.3, 2.32, -1.2), 0.15), ((1.62, 2.12, -1.3), 0.12), ((0.96, 2.14, -1.3), 0.12)):
        coda.append(spike((1.21, 1.72, -1.41), tip, r, ORANGE, ORANGE_D, tris=60))

    pieces = {
        "corpo": {"pivot": (0, 0.85, -0.1), "blobs": corpo},
        "testa": {"pivot": (0, 1.72, 0.0), "blobs": testa},
        "palpebre": {"pivot": (0, 2.61, 0.9), "blobs": lids, "hide": hide_lids(lids, head)},
        "coda": {"pivot": (0, 0.92, -0.65), "blobs": coda},
    }
    for d, side in ((-1, "S"), (1, "D")):
        pieces["braccio" + side] = {"pivot": (d * 0.44, 1.52, 0.18), "blobs": arm(d, skin, (d * 0.42, 1.55, 0.14), (d * 0.82, 1.38, 0.45), (d * 0.66, 1.42, 0.88), r=0.15)}
        leg = chain([(d * 0.4, 0.82, -0.12), (d * 0.56, 0.45, -0.24), (d * 0.56, 0.14, 0.08)], [0.29, 0.2, 0.14]).add(ell((d * 0.57, 0.14, 0.26), (0.27, 0.15, 0.36)), 0.08)
        toes = [V(d * 0.57 + k * 0.16, 0.14, 0.58 - 0.05 * abs(k)) for k in (-1, 0, 1)]
        for t in toes:
            leg = leg.add(ell(t - V(0, 0, 0.04), (0.09, 0.11, 0.12)), 0.03)
        sickle = Blob(chain(curve((d * 0.57, 0.22, 0.42), (d * 0.57, 0.52, 0.56), (d * 0.57, 0.24, 0.72), 5), [0.07, 0.062, 0.048, 0.03, 0.012]), flat(IVORY), 34, line=0.02, h=0.012, ao=False)
        pieces["zampa" + side] = {"pivot": (d * 0.42, 0.8, -0.12), "blobs": [Blob(leg.floor(0), skin, 240, h=0.022)] + claws(toes) + [sickle]}
    return pieces
