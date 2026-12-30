"""TICK-TOCK, il topolino (pal_ticktock). Ossatura bipede_ali; tratto unico: abbraccia un orologio da taschino, coda a lancetta."""

import numpy as np

from lib import INK, Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import GOLD, GOLD_D, PINK, arm, cheeks, eyes, fade, flat, hide_lids, mouth, paw, spot, tail

OSSATURA = "bipede_ali"
MOSSE = {"velocita": 1.2, "peso": 0.8}
SKIN, SKIN_D = rgb("F0953A"), rgb("C25F22")
CREAM, ROSA = rgb("FFF3D2"), rgb("FF5C9E")


def skin(P, N):
    col = mix(np.tile(SKIN, (len(P), 1)), SKIN_D, np.clip(-N[:, 2], 0, 1) * 0.5)
    return mix(col, rgb("FFB45C"), np.clip(N[:, 1], 0, 1) ** 2 * 0.7)


def pezzi():
    head = ell((0, 2.1, 0.08), (1.06, 0.9, 0.88)).add(ell((0, 1.74, 0.82), (0.46, 0.31, 0.4)), 0.2)
    for d in (-1, 1):
        head = head.add(ell((d * 0.66, 1.82, 0.22), (0.45, 0.38, 0.45)), 0.18)

    def head_paint(P, N):
        col = skin(P, N)
        col = spot(col, P, (0, 1.68), 0.55, 0.36, CREAM, front=0.7)
        col = cheeks(col, P, 0.78, 1.8, front=0.2)
        for d in (-1, 1):  # lentiggini dei baffi
            for k in ((0.3, 1.76), (0.42, 1.7), (0.4, 1.82)):
                col = mix(col, SKIN_D, soft(1.0, np.hypot(P[:, 0] - d * k[0], P[:, 1] - k[1]) / 0.028, 0.3) * (P[:, 2] > 0.7))
        col = mouth(col, P, 1.66, w=0.2, depth=0.12, fang=False, front=0.7)
        ax, y, f = np.abs(P[:, 0]), P[:, 1], P[:, 2] > 0.7
        box = np.maximum(np.maximum(ax - 0.095, y - 1.64), 1.47 - y)  # due dentoni
        col = mix(col, INK, soft(0.022, box, 0.008) * f)
        col = mix(col, rgb("FFFFFF"), soft(0.0, box, 0.008) * f)
        return mix(col, INK, soft(0.009, ax, 0.004) * soft(0.0, box, 0.004) * f)

    occhi, lids = eyes(head, 0.47, 2.19, head_paint, rx=0.32, ry=0.39, iris=("6A2410", "FF9A2E"))
    nose = Blob(ell((0, 1.91, 1.22), (0.14, 0.1, 0.09)), fade(rgb("C9145F"), rgb("FF77AE"), (0, 1.8, 1.2), (0, 2.02, 1.2)), 90, line=0.028, h=0.012)
    testa = [Blob(head, head_paint, 1150, uv=1.4, front=True), nose] + occhi
    lock = np.concatenate((curve((0, 2.88, 0.1), (-0.05, 3.4, 0.12), (0.22, 3.38, 0.14), 6), curve((0.22, 3.38, 0.14), (0.42, 3.34, 0.15), (0.32, 3.18, 0.16), 5)[1:]))
    testa.append(Blob(chain(lock, np.linspace(0.14, 0.055, len(lock))), fade(SKIN, rgb("FFC46B"), (0, 2.9, 0), (0, 3.35, 0)), 150, line=0.032, h=0.016))  # ricciolo
    for d in (-1, 1):
        c = V(d * 0.96, 2.76, -0.08)
        A = frame((d * 0.22, -0.05, 1))
        disc = ell(c, (0.66, 0.66, 0.17), A)

        def paint(P, N, c=c, A=A):
            q = (P - c) @ A.T
            r = np.hypot(q[:, 0], q[:, 1]) / 0.66
            col = mix(np.tile(GOLD, (len(P), 1)), GOLD_D, soft(0, q[:, 1], 0.5))
            inner = mix(np.tile(ROSA, (len(P), 1)), rgb("FFA8CB"), (q[:, 1] + 0.1) / 0.5)
            inner = np.where((q[:, 2] > 0)[:, None], inner, skin(P, N))
            col = mix(col, inner, soft(0.74, r, 0.03))
            return mix(col, rgb("FFF3B0"), soft(1.0, np.hypot((r - 0.87) / 0.06, (np.arctan2(q[:, 1], q[:, 0]) - 2.2) / 0.5), 0.3))

        testa.append(Blob(disc, paint, 260, h=0.022))

    def body_paint(P, N):
        col = spot(skin(P, N), P, (0, 0.75), 0.55, 0.65, CREAM, front=0.1)
        r = np.hypot(P[:, 0], P[:, 1] - 0.95)  # quadrante disegnato sulla schiena
        a = np.arctan2(P[:, 0], P[:, 1] - 0.95)
        dots = np.hypot(((a / (np.pi / 3) + 0.5) % 1 - 0.5) * (np.pi / 3) * r, r - 0.36)
        return mix(col, CREAM, (soft(0.065, dots, 0.012) + soft(0.09, r, 0.012)) * (P[:, 2] < -0.4))

    wc = V(0, 0.77, 0.55)
    watch = ell(wc, (0.53, 0.53, 0.2))

    def watch_paint(P, N):
        x, y = P[:, 0] - wc[0], P[:, 1] - wc[1]
        r = np.hypot(x, y) / 0.53
        col = mix(np.tile(GOLD, (len(P), 1)), GOLD_D, soft(0, y, 0.45))
        front = P[:, 2] > wc[2]
        face = soft(0.76, r, 0.025) * front
        col = mix(col, INK, soft(0.82, r, 0.025) * front)
        col = mix(col, rgb("FFFBEA"), face)
        a = np.arctan2(x, y)
        sector = np.abs((a / (np.pi / 6) + 0.5) % 1 - 0.5) * (np.pi / 6) * np.maximum(r, 0.01) * 0.53
        big = np.abs((a / (np.pi / 2) + 0.5) % 1 - 0.5) < 0.12
        col = mix(col, rgb("7A2FD0"), soft(0.022, sector, 0.006) * (r > np.where(big, 0.48, 0.58)) * (r < 0.7) * front)
        for (tx, ty), w in (((-0.17, 0.11), 0.034), ((0.21, 0.21), 0.026)):  # lancette alle 10 e 10
            t = np.clip((x * tx + y * ty) / (tx * tx + ty * ty), 0, 1)
            col = mix(col, INK, soft(w, np.hypot(x - t * tx, y - t * ty), 0.008) * front)
        return mix(col, rgb("FF2F7E"), soft(0.06, np.hypot(x, y), 0.008) * front)

    corpo = [
        Blob(ell((0, 0.8, -0.12), (0.7, 0.74, 0.62)), body_paint, 480),
        Blob(watch, watch_paint, 420, uv=2.0, h=0.018),
        Blob(ell((0, 1.34, 0.58), (0.14, 0.12, 0.1)), fade(GOLD_D, GOLD, (0, 1.24, 0), (0, 1.44, 0)), 70, line=0.028, h=0.016),
    ]
    for d in (-1, 1):
        corpo += arm(d, skin, (d * 0.5, 1.15, 0.1), (d * 0.76, 0.85, 0.38), (d * 0.52, 0.74, 0.72), r=0.165, nail=CREAM)

    path = np.concatenate((curve((0, 0.45, -0.5), (0.1, -0.02, -1.45), (1.0, 0.42, -1.14), 8), curve((1.0, 0.42, -1.14), (1.75, 0.8, -0.9), (1.34, 1.42, -0.5), 8)[1:]))
    tip = path[-1]
    u = V(-0.3, 1, 0.15)
    hand = np.array([(-0.07, -0.05), (0.07, -0.05), (0.06, 0.2), (0.3, 0.16), (0, 0.72), (-0.3, 0.16), (-0.06, 0.2)])
    coda = [
        tail(path, 0.17, 0.085, fade(rgb("E8337F"), ROSA, (0, 0.2, 0), (0, 1.3, 0)), 260),
        Blob(plate(tip, frame((-0.1, -0.1, 1), u), hand, 0.14, 0.04), fade(GOLD_D, GOLD, tip, tip + u * 0.6), 150, line=0.034, h=0.018),
        Blob(ell(tip, (0.16, 0.16, 0.12)), flat(GOLD), 70, line=0.03, h=0.018),
    ]

    return {
        "corpo": {"pivot": (0, 0.55, -0.05), "blobs": corpo},
        "testa": {"pivot": (0, 1.35, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.19, 0.8), "blobs": lids, "hide": hide_lids(lids, head)},
        "coda": {"pivot": (0, 0.5, -0.55), "blobs": coda},
        "zampaS": {"pivot": (-0.5, 0.45, -0.05), "blobs": paw(-1, skin, x=0.53, z=0.24, rx=0.31, rz=0.42, tris=270)},
        "zampaD": {"pivot": (0.5, 0.45, -0.05), "blobs": paw(1, skin, x=0.53, z=0.24, rx=0.31, rz=0.42, tris=270)},
    }
