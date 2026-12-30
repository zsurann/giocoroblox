"""SAKURA, la volpe sacra. Ossatura quadrupede; tratto unico: ventaglio di cinque code con le punte di fuoco d'oro."""

import numpy as np

from lib import INK, Blob, V, chain, curve, ell, mix, rgb, soft
from parts import WHITE, cheeks, ear, eyes, flat, hide_lids, leg, mouth, spot, tuft

OSSATURA = "quadrupede"
MOSSE = {"velocita": 1.05, "peso": 0.85}
FUR, FUR_D = rgb("FFF7FA"), rgb("F3C7E0")
RED, RED_D, GOLD, SUN = rgb("FF1F52"), rgb("B90B45"), rgb("FFC31F"), rgb("FFF06A")


def skin(P, N):
    return mix(np.tile(FUR, (len(P), 1)), FUR_D, np.clip((-P[:, 2] - 0.1) / 1.6, 0, 1) * 0.7)


def pezzi():
    head = ell((0, 2.03, 0.3), (1.05, 0.88, 0.88))
    for d in (-1, 1):  # guance a ciuffi appuntiti
        head = head.add(chain([(d * 0.55, 1.82, 0.4), (d * 1.42, 1.72, 0.22)], [0.36, 0.035]), 0.13)
        head = head.add(chain([(d * 0.5, 1.62, 0.4), (d * 1.16, 1.34, 0.25)], [0.3, 0.03]), 0.11)
    head = head.add(ell((0, 1.72, 1.04), (0.38, 0.26, 0.36)), 0.14)

    def head_paint(P, N):
        col = skin(P, N)
        x, y, front = P[:, 0], P[:, 1], P[:, 2] > 0.3
        col = cheeks(col, P, 0.74, 1.76, 0.22, 0.13)
        for d in (-1, 1):  # trucco rosso da volpe sacra: virgole all'angolo dell'occhio e sulle guance
            for dy, w in ((0.0, 0.05), (-0.18, 0.038)):
                u = d * x - 0.83
                v = y - (2.14 + dy) - 0.55 * u
                col = mix(col, RED, soft(1.0, np.hypot((u - 0.13) / 0.2, v / w), 0.25) * front)
        gem = np.abs(x) / 0.14 + np.abs(y - 2.63) / 0.25
        col = mix(col, RED, soft(1.0, gem, 0.1) * front)
        col = mix(col, GOLD, soft(0.45, gem, 0.1) * front)
        for d in (-1, 1):
            col = mix(col, RED, soft(1.0, np.hypot((x - d * 0.22) / 0.055, (y - 2.53) / 0.07), 0.3) * front)
        return mouth(col, P, 1.63, w=0.2, depth=0.14, front=0.9)

    open_eyes, lids = eyes(head, 0.47, 2.14, head_paint, rx=0.31, ry=0.38, start_z=0.3, iris=("8C0F4E", "FF4FA0"))
    testa = [Blob(head, head_paint, 1150, uv=1.4, front=True)] + open_eyes
    testa.append(Blob(ell((0, 1.8, 1.39), (0.11, 0.08, 0.075)), flat(INK), 40, line=0, h=0.014, ao=False))

    def ear_paint(P, N):
        return mix(skin(P, N), RED, soft(P[:, 1], 3.14, 0.08))

    for d in (-1, 1):
        testa.append(ear("punta", d, (d * 0.6, 2.62, 0.12), ear_paint, rgb("FF2F68"), size=1.3, tris=130))

    body = ell((0, 1.02, -0.36), (0.66, 0.6, 0.78)).add(ell((0, 1.22, 0.02), (0.52, 0.55, 0.45)), 0.25)

    def body_paint(P, N):
        col = skin(P, N)
        col = mix(col, RED, soft(0.1, np.abs(P[:, 1] - 1.33 + P[:, 2] * 0.34), 0.03) * (P[:, 2] > -0.55))  # collare
        return mix(col, rgb("FFD9EA"), soft(0.95, P[:, 1], 0.2) * (P[:, 2] > 0))

    corpo = [Blob(body, body_paint, 560)]
    bell = ell((0, 1.14, 0.56), (0.19, 0.19, 0.17))

    def bell_paint(P, N):
        col = mix(np.tile(GOLD, (len(P), 1)), SUN, (P[:, 1] - 1.12) / 0.14)
        slot = (np.abs(P[:, 0]) < 0.022) & (P[:, 1] < 1.11) | (np.hypot(P[:, 0], P[:, 1] - 1.12) < 0.045)
        return mix(col, INK, (slot & (P[:, 2] > 0.62)) * 1.0)

    corpo.append(Blob(bell, bell_paint, 90, line=0.028, h=0.016, uv=1.6))

    # cinque code a ventaglio, gonfie in mezzo e a punta
    coda = []
    base = V(0, 1.0, -0.95)
    for i in (-2, -1, 0, 1, 2):
        a = i * np.radians(41)
        end = base + V(np.sin(a) * 2.68, np.cos(a) * 2.3 + 0.1 * abs(i), -0.45 + 0.05 * abs(i))
        mid = base + V(np.sin(a) * 0.75, np.cos(a) * 0.75 - 0.1, -1.0)
        path = curve(base, mid, end, 11)
        u = np.linspace(0, 1, 11)
        radii = 0.11 + 0.27 * np.sin(np.pi * u * 0.88) ** 1.3
        radii[-3:] = (0.22, 0.12, 0.015)
        axis = (end - base) / np.linalg.norm(end - base)
        length = np.linalg.norm(end - base)

        def paint(P, N, axis=axis, length=length):
            q = P - base
            t = q @ axis / length
            side = np.cross(axis, (0, 0, 1))
            t = t + 0.045 * np.abs(((q @ side) / 0.17) % 2 - 1)  # bordo a fiamma
            col = mix(np.tile(FUR, (len(P), 1)), RED, (t - 0.18) / 0.22)
            col = mix(col, GOLD, soft(-0.7, -t, 0.025))
            return mix(col, SUN, (t - 0.82) / 0.14)

        coda.append(Blob(chain(path, radii), paint, 230, h=0.026))

    pieces = {
        "corpo": {"pivot": (0, 1.0, -0.35), "blobs": corpo},
        "testa": {"pivot": (0, 1.45, 0.1), "blobs": testa},
        "palpebre": {"pivot": (0, 2.14, 1.1), "blobs": lids, "hide": hide_lids(lids, head)},
        "coda": {"pivot": (0, 1.05, -0.95), "blobs": coda},
    }

    def sock(P, N):
        return mix(skin(P, N), RED, soft(0.4 + 0.05 * np.abs(((P[:, 0] + P[:, 2]) / 0.1) % 2 - 1), P[:, 1], 0.025))

    for d, side in ((-1, "S"), (1, "D")):
        for z, end in ((0.18, "A"), (-0.78, "P")):
            pieces[f"zampa{end}{side}"] = {"pivot": (d * 0.42, 0.8, z), "blobs": leg(d, z, sock, x=0.45, top=0.92, r=0.23, tris=150)}
    return pieces
