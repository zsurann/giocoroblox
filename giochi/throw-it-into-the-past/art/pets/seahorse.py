"""BUBBLES, il cavalluccio marino (pal_seahorse). Ossatura galleggiante; tratto unico: la coda a ricciolo stringe una perla gigante, e fa le bolle."""

import numpy as np

from lib import INK, Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import GOLD, GOLD_D, cheeks, eyes, fade, fin, flat, hide_lids, spike

OSSATURA = "galleggiante"
MOSSE = {"velocita": 1.1, "peso": 0.8}
SEA, SEA_D, SEA_L = rgb("0FD6C4"), rgb("0886A8"), rgb("6FFFE0")
CORAL, CORAL_L, PEARL, PEARL_D = rgb("FF4F6E"), rgb("FFA24D"), rgb("FFF6DC"), rgb("FFC27A")


def skin(P, N):
    col = mix(np.tile(SEA, (len(P), 1)), SEA_D, np.clip(-N[:, 2], 0, 1) * 0.6)
    return mix(col, SEA_L, np.clip(N[:, 1], 0, 1) ** 2 * 0.6)


def body_paint(P, N):
    col = skin(P, N)
    belly = soft(1.0, np.hypot(P[:, 0] / 0.45, (P[:, 1] - 1.15) / 0.75), 0.1) * (P[:, 2] > 0.02)
    col = mix(col, PEARL, belly)
    col = mix(col, PEARL_D, soft(0.1, np.abs((P[:, 1] / 0.21) % 1 - 0.5), 0.08) * belly)
    ring = soft(0.06, np.abs(P[:, 1] - 1.62 - 0.25 * (P[:, 0] ** 2 - P[:, 2] * 0.3)), 0.012)
    col = mix(col, GOLD, ring)
    return col


def pezzi():
    head = ell((0, 2.3, 0.05), (0.92, 0.82, 0.8)).add(chain([(0, 2.04, 0.55), (0, 1.94, 1.1)], [0.31, 0.21]), 0.16).add(ell((0, 1.93, 1.17), (0.23, 0.23, 0.14)), 0.05)

    def head_paint(P, N):
        col = skin(P, N)
        col = mix(col, PEARL, soft(1.0, np.hypot(P[:, 0] / 0.5, (P[:, 1] - 1.8) / 0.34), 0.15) * (P[:, 2] > 0.45))
        r = np.hypot(P[:, 0], P[:, 1] - 1.93)
        tip = P[:, 2] > 1.12
        col = mix(col, CORAL, soft(0.25, r, 0.02) * tip)  # labbra a "o"
        col = mix(col, INK, soft(0.118, r, 0.015) * tip)
        col = mix(col, rgb("8A1848"), soft(0.09, r, 0.015) * tip)
        col = mix(col, rgb("FFC9D6"), soft(1.0, np.hypot((P[:, 0] + 0.09) / 0.07, (P[:, 1] - 2.13) / 0.035), 0.3) * tip)
        col = cheeks(col, P, 0.64, 2.02, rx=0.22, ry=0.14, color=rgb("FF5C9E"), front=0.3)
        for x, y in ((0, 2.95), (-0.17, 2.86), (0.17, 2.86)):  # lentiggini d'oro
            col = mix(col, GOLD, soft(1.0, np.hypot(P[:, 0] - x, P[:, 1] - y) / 0.06, 0.2) * (P[:, 2] > 0.2))
        return col

    occhi, lids = eyes(head, 0.43, 2.43, head_paint, rx=0.31, ry=0.38, iris=("0B4E8C", "18C9E8"))
    testa = [Blob(head, head_paint, 1100, uv=1.5, front=True)] + occhi
    # cresta di corallo, dalla fronte alla nuca
    for (y, z), (ty, tz), r in (((2.92, 0.22), (3.4, 0.36), 0.2), ((2.98, -0.18), (3.43, -0.32), 0.21), ((2.72, -0.5), (3.0, -0.86), 0.19), ((2.3, -0.64), (2.34, -1.04), 0.16)):
        testa.append(spike((0, y - 0.08, z), (0, ty, tz), r, color=CORAL_L, dark=CORAL, lean=(0, 0.04, -0.06), tris=90))
    for d in (-1, 1):  # corna di corallo: si vedono di fronte
        horn_ = chain([(d * 0.38, 2.9, 0.08), (d * 0.58, 3.24, 0.08)], [0.14, 0.09]).add(chain([(d * 0.52, 3.12, 0.08), (d * 0.82, 3.17, 0.08)], [0.09, 0.07]), 0.04)
        testa.append(Blob(horn_, fade(CORAL, CORAL_L, (0, 2.9, 0), (0, 3.3, 0)), 110, line=0.032, h=0.018))
    fan = [(0, -0.2), (0.42, -0.16), (0.3, 0.06), (0.58, 0.22), (0.34, 0.34), (0.46, 0.62), (0.12, 0.46), (0, 0.24)]
    for d in (-1, 1):  # orecchie a ventaglio
        A = frame((d * 0.35, 0, 1))
        if d < 0:
            A = A * np.array((-1, 1, 1))[:, None]
        o = V(d * 0.76, 2.42, -0.12)
        paint = lambda P, N, o=o: mix(CORAL, CORAL_L, (np.linalg.norm(P - o, axis=1) - 0.15) / 0.4)
        testa.append(Blob(plate(o, A, np.array(fan) * 0.8, 0.13, 0.05), paint, 130, line=0.032, h=0.02))

    body = ell((0, 1.42, -0.1), (0.56, 0.68, 0.52)).add(chain([(0, 1.25, -0.12), (0, 0.78, -0.24)], [0.46, 0.34]), 0.15)
    pearl_at = V(0, 1.53, 0.45)
    corpo = [Blob(body, body_paint, 620, uv=1.3), Blob(ell(pearl_at, (0.13, 0.13, 0.11)), fade(PEARL_D, rgb("FFFFFF"), pearl_at - (0, 0.12, 0), pearl_at + (0, 0.1, 0)), 80, line=0.028, h=0.014)]
    for k in range(3):  # pinna dorsale
        y = 1.55 - 0.3 * k
        corpo.append(spike((0, y, -0.45), (0, y + 0.14, -0.9 + 0.04 * k), 0.15, color=CORAL_L, dark=CORAL, tris=60))

    path = np.concatenate((
        curve((0, 0.85, -0.24), (-0.3, 0.02, -0.5), (0.3, 0.17, 0.05), 9),
        curve((0.3, 0.17, 0.05), (1.02, 0.28, 0.5), (1.05, 0.82, 0.42), 8)[1:],
        curve((1.05, 0.82, 0.42), (0.86, 1.3, 0.3), (0.45, 1.0, 0.3), 8)[1:],
    ))
    ringed = lambda P, N: mix(skin(P, N), PEARL, soft(0.1, np.abs((np.linalg.norm(P - V(0.5, 0.6, 0.3), axis=1) / 0.3 + np.arctan2(P[:, 1] - 0.6, P[:, 0] - 0.5) * 1.9) % 1 - 0.5), 0.08) * 0.55)
    c = V(0.5, 0.66, 0.38)

    def pearl_paint(P, N):
        q = P - c
        col = mix(np.tile(rgb("FF8FD0"), (len(P), 1)), rgb("FFF0F8"), (q[:, 1] + 0.1) / 0.3)
        col = mix(col, rgb("9BE8FF"), np.clip(-q[:, 0] / 0.3, 0, 1) * 0.7)
        return mix(col, rgb("FFFFFF"), soft(1.0, np.hypot((q[:, 0] + 0.11) / 0.09, (q[:, 1] - 0.11) / 0.075), 0.2) * (q[:, 2] > 0))

    coda = [Blob(chain(path, np.linspace(0.34, 0.09, len(path))).floor(0.0), ringed, 560), Blob(ell(c, (0.34, 0.34, 0.3)), pearl_paint, 260, uv=1.5, h=0.02)]

    def pinna(d):
        root = (d * 0.42, 1.42, -0.22)
        outline = [(d * x, y) for x, y in ((0, -0.2), (0.46, -0.36), (0.5, -0.08), (0.82, 0.02), (0.58, 0.24), (0.78, 0.52), (0.36, 0.44), (0, 0.18))]
        if d < 0:
            outline = outline[::-1]
        return [fin(root, (0, 0, 1), (0, 1, 0), outline, CORAL, CORAL_L, tris=170, thick=0.12)]

    def bubble(x, y, z, r):
        c = V(x, y, z)

        def paint(P, N):
            q = (P - c) / r
            col = mix(np.tile(rgb("58D8FF"), (len(P), 1)), rgb("D9FBFF"), np.hypot(q[:, 0], q[:, 1]) * -1.2 + 1.2)
            col = mix(col, rgb("FF9BE8"), np.clip(-q[:, 1], 0, 1) * 0.6)
            return mix(col, rgb("FFFFFF"), soft(1.0, np.hypot((q[:, 0] + 0.35) / 0.3, (q[:, 1] - 0.38) / 0.24), 0.2) * (q[:, 2] > 0))

        return Blob(ell(c, (r, r, r)), paint, 130, line=0.022, h=0.012, shade=False, ao=False, uv=1.5)

    return {
        "corpo": {"pivot": (0, 1.25, -0.15), "blobs": corpo},
        "testa": {"pivot": (0, 1.8, -0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.43, 0.7), "blobs": lids, "hide": hide_lids(lids, head)},
        "pinnaS": {"pivot": (-0.45, 1.45, -0.22), "blobs": pinna(-1)},
        "pinnaD": {"pivot": (0.45, 1.45, -0.22), "blobs": pinna(1)},
        "coda": {"pivot": (0, 0.85, -0.24), "blobs": coda},
        "extra": {"pivot": (0.1, 1.93, 1.2), "vola": True, "blobs": [bubble(0.52, 1.76, 1.3, 0.16), bubble(0.94, 2.03, 1.1, 0.12), bubble(1.1, 2.45, 0.85, 0.08)]},
    }
