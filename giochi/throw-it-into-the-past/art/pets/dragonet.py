"""PEBBLE, il draghetto (pal_dragonet). Ossatura bipede_ali; tratto unico: ali magenta e cresta d'oro."""

import numpy as np

from lib import Blob, V, curve, ell, mix, rgb, soft
from parts import arm, cheeks, ear, eyes, flat, hide_lids, horn, mouth, nostrils, paw, spade, spike, spot, tail, wing

OSSATURA = "bipede_ali"
SKIN, SKIN_D = rgb("8A72F2"), rgb("5A43C9")
BELLY, BELLY_D = rgb("FFF1C4"), rgb("F2B866")


def skin(P, N):
    return mix(flat(SKIN)(P, N), SKIN_D, np.clip((-P[:, 2] - 0.2) / 1.4, 0, 1) * 0.55)  # schiena piu' scura


def pezzi():
    # testa: cranio, guance, muso
    head = ell((0, 2.02, 0.1), (1.12, 0.94, 0.94))
    for d in (-1, 1):
        head = head.add(ell((d * 0.58, 1.66, 0.4), (0.52, 0.35, 0.46)), 0.22)
    head = head.add(ell((0, 1.63, 0.9), (0.52, 0.31, 0.43)), 0.17)

    def head_paint(P, N):
        col = skin(P, N)
        front = P[:, 2] > 0.55
        col = spot(col, P, (0, 1.56), 0.5, 0.27, rgb("BFAEFF"), 0.5, 0.55)  # muso piu' chiaro
        col = cheeks(col, P, 0.76, 1.7)
        for d in (-1, 1):  # sopracciglia di luce
            brow = np.abs(np.hypot(P[:, 0] - d * 0.54, P[:, 1] - 2.24) - 0.48)
            col = mix(col, rgb("B9A8FF"), soft(0.025, brow, 0.02) * soft(0.2, np.abs(P[:, 0] - d * 0.55), 0.1) * (P[:, 1] > 2.46) * front)
        col = nostrils(col, P, 0.15, 1.755)
        col = mouth(col, P, 1.555)
        for x, y, r in ((-0.2, 2.62, 0.075), (0.02, 2.72, 0.095), (0.23, 2.62, 0.065)):  # scagliette
            col = mix(col, SKIN_D, soft(1.0, np.hypot((P[:, 0] - x) / r, (P[:, 1] - y) / (r * 0.8)), 0.35) * front * 0.8)
        return col

    open_eyes, lids = eyes(head, 0.52, 2.15, head_paint, rx=0.35, ry=0.42)
    testa = [Blob(head, head_paint, 1180, uv=1.4, front=True)] + open_eyes
    for d in (-1, 1):
        testa.append(horn((d * 0.52, 2.72, -0.05), (d * 0.9, 3.06, -0.12), (d * 0.9, 3.3, -0.55), tris=110))
        testa.append(ear("pinna", d, (d * 1.0, 1.98, -0.08), skin))
        testa.append(spike((d * 0.21, 2.76, 0.42), (d * 0.28, 3.05, 0.4), 0.095, tris=34))
    for y, z, tall, r in ((2.86, 0.34, 0.36, 0.16), (2.9, -0.1, 0.34, 0.17), (2.73, -0.5, 0.28, 0.15)):  # cresta
        testa.append(spike((0, y - 0.1, z), (0, y + tall, z - 0.2), r, lean=(0, tall * 0.3, 0.1)))

    body = ell((0, 0.68, -0.1), (0.72, 0.58, 0.64)).add(ell((0, 1.12, -0.02), (0.5, 0.46, 0.46)), 0.3)

    def body_paint(P, N):
        col = skin(P, N)
        x, y, front = P[:, 0], P[:, 1], P[:, 2] > 0.0
        belly = np.hypot(x / (0.5 - 0.1 * np.clip((y - 0.7) / 0.6, 0, 1)), (y - 0.74) / 0.62)
        col = mix(col, SKIN_D, soft(1.1, belly, 0.05) * front * 0.55)
        cream = mix(BELLY, BELLY_D, (0.75 - y) / 0.6)
        cream = mix(cream, BELLY_D, soft(0.02, np.abs(((y + x * x * 0.55) / 0.19) % 1 - 0.5) * 0.19, 0.015) * 0.85)
        return np.where(((belly < 1.0) & front)[:, None], cream, col)

    corpo = [Blob(body, body_paint, 520, uv=1.2)]
    for d in (-1, 1):
        corpo += arm(d, skin, (d * 0.47, 1.06, 0.18), (d * 0.53, 0.78, 0.47), (d * 0.36, 0.66, 0.66))
    for y, z in ((1.22, -0.5), (0.86, -0.7)):
        corpo.append(spike((0, y, z + 0.08), (0, y + 0.22, z - 0.2), 0.14, lean=(0, 0.02, -0.08), tris=48))

    path = np.concatenate(
        (curve((0, 0.6, -0.45), (-0.2, 0.0, -1.6), (-1.15, 0.34, -1.25), 8), curve((-1.15, 0.34, -1.25), (-1.95, 0.62, -0.9), (-1.72, 1.12, -0.5), 8)[1:])
    )
    coda = [tail(path, 0.34, 0.085, lambda P, N: mix(skin(P, N), rgb("BFAEFF"), np.clip(-N[:, 1] * 1.5, 0, 1)), 340)]
    coda.append(spade((-1.72, 1.08, -0.5)))
    for i, r in ((4, 0.11), (8, 0.095), (11, 0.075)):
        a = path[i] + V(0, 0.29 - 0.255 * i / (len(path) - 1), 0)
        coda.append(spike(a, a + V(-0.04, 0.17, -0.07), r, tris=40))

    def ala(d):
        return wing(d, (d * 0.3, 1.2, -0.38), skin, rgb("E0136F"), rgb("FF5AA6"), size=1.07, sweep=0.26, tris=200)

    return {
        "corpo": {"pivot": (0, 0.55, -0.05), "blobs": corpo},
        "testa": {"pivot": (0, 1.3, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.15, 0.8), "blobs": lids, "hide": hide_lids(lids, head)},
        "alaS": {"pivot": (-0.34, 1.22, -0.4), "blobs": ala(-1)},
        "alaD": {"pivot": (0.34, 1.22, -0.4), "blobs": ala(1)},
        "coda": {"pivot": (0, 0.6, -0.55), "blobs": coda},
        "zampaS": {"pivot": (-0.56, 0.45, -0.05), "blobs": paw(-1, skin, tris=290)},
        "zampaD": {"pivot": (0.56, 0.45, -0.05), "blobs": paw(1, skin, tris=290)},
    }
