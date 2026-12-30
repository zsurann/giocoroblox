"""PIXEL, il gatto ologramma DJ. Ossatura quadrupede; tratto unico: cuffie al neon e coda col cuore luminoso."""

import numpy as np

from lib import INK, Blob, V, chain, curve, ell, frame, mix, plate, rgb, soft
from parts import cheeks, ear, eyes, flat, glow, hide_lids, leg, spot

OSSATURA = "quadrupede"
MOSSE = {"velocita": 1.2, "peso": 0.8, "extra": 0.0}  # extra = dischi al neon, fermi sulle cuffie
LILAC, LILAC_D = rgb("9B5CFF"), rgb("6A2FE0")
CYAN, PINK, NIGHT = rgb("2FF0FF"), rgb("FF3FC4"), rgb("2A1466")


def skin(P, N):
    col = mix(np.tile(LILAC, (len(P), 1)), LILAC_D, np.clip((-P[:, 2] - 0.2) / 1.3, 0, 1) * 0.7)
    line = np.abs((P[:, 1] / 0.21) % 1 - 0.5) < 0.09  # righe da ologramma, solo dietro
    return mix(col, CYAN, line * soft(-0.25, P[:, 2], 0.3) * 0.55)


def pezzi():
    head = ell((0, 2.02, 0.2), (1.16, 0.84, 0.86))
    for d in (-1, 1):
        head = head.add(ell((d * 0.62, 1.74, 0.45), (0.58, 0.4, 0.46)), 0.2)
    head = head.add(ell((0, 1.7, 0.92), (0.36, 0.22, 0.24)), 0.12)

    def head_paint(P, N):
        col = skin(P, N)
        x, y, front = P[:, 0], P[:, 1], P[:, 2] > 0.6
        col = spot(col, P, (0, 1.64), 0.42, 0.24, rgb("E6D6FF"), 0.35, 0.7)
        col = cheeks(col, P, 0.8, 1.76, 0.21, 0.12)
        for x0, h in ((-0.24, 0.17), (0.0, 0.24), (0.24, 0.17)):  # strisce in fronte
            col = mix(col, CYAN, soft(1.0, np.hypot((x - x0) / 0.052, (y - 2.66) / h), 0.25) * front)
        col = mix(col, PINK, soft(1.0, np.abs(x) / 0.11 + np.abs(y - 1.8) / 0.075 + (y - 1.8) * 3, 0.15) * front)  # nasino
        # boccuccia da gatto: due archetti e una linguetta
        tongue = np.hypot(x / 0.075, (y - 1.56) / 0.09) < 1
        col = mix(col, PINK, (tongue & (y < 1.615) & front) * 1.0)
        for d in (-1, 1):
            r = np.hypot(x - d * 0.085, y - 1.665)
            col = mix(col, INK, soft(0.019, np.abs(r - 0.085), 0.012) * (y < 1.655) * front)
        col = mix(col, INK, soft(0.016, np.abs(x), 0.01) * ((y > 1.66) & (y < 1.76)) * front)
        return col

    open_eyes, lids = eyes(head, 0.5, 2.12, head_paint, rx=0.35, ry=0.41, start_z=0.3, iris=("0A3C86", "14D8FF"))
    testa = [Blob(head, head_paint, 1050, uv=1.4, front=True)] + open_eyes
    for d in (-1, 1):
        testa.append(ear("punta", d, (d * 0.55, 2.66, 0.18), skin, PINK, size=1.18, tris=120))
        for i, (a, b) in enumerate((((0.74, 1.76, 0.66), (1.48, 1.9, 0.76)), ((0.72, 1.64, 0.66), (1.42, 1.54, 0.74)))):  # baffi al neon
            testa.append(Blob(chain([(d * a[0], a[1], a[2]), (d * b[0], b[1], b[2])], [0.036, 0.018]), flat(CYAN), 22, line=0.018, h=0.012, ao=False, shade=False))

    # cuffie: archetto e due padiglioni
    t = np.linspace(0, np.pi, 17)
    arc = np.stack((1.26 * np.cos(t), 1.98 + 1.02 * np.sin(t), np.full(17, -0.17)), 1)
    testa.append(Blob(chain(arc, np.full(17, 0.1)), lambda P, N: mix(np.tile(NIGHT, (len(P), 1)), CYAN, soft(0.03, np.abs(P[:, 2] + 0.17), 0.015) * (N[:, 1] > 0.3)), 200, line=0.034, h=0.022))
    neon = []
    for d in (-1, 1):
        testa.append(Blob(ell((d * 1.24, 1.98, -0.05), (0.24, 0.5, 0.5)), flat(NIGHT), 160, line=0.038, h=0.024))
        neon.append(glow(ell((d * 1.43, 1.98, -0.05), (0.1, 0.37, 0.37)), PINK, 90))
        neon.append(glow(ell((d * 1.52, 1.98, -0.05), (0.06, 0.17, 0.17)), CYAN, 40, 0.014))

    strip = np.stack((1.34 * np.cos(t), 1.98 + 1.09 * np.sin(t), np.full(17, -0.17)), 1)  # filo al neon: unisce i due dischi
    neon.append(glow(chain(strip, np.full(17, 0.045)), CYAN, 150, 0.014))

    body = ell((0, 0.98, -0.36), (0.63, 0.58, 0.74)).add(ell((0, 1.2, -0.02), (0.46, 0.5, 0.42)), 0.25)

    def body_paint(P, N):
        col = skin(P, N)
        x, y = P[:, 0], P[:, 1]
        front = P[:, 2] > -0.05
        col = mix(col, CYAN, soft(1.0, np.hypot(x / 0.44, (y - 0.96) / 0.52), 0.06) * front)
        hx, hy = np.abs(x) / 0.2, (y - 1.0) / 0.2  # cuore sul petto
        col = mix(col, PINK, soft(1.0, np.hypot(hx, hy * 1.15 - np.sqrt(np.minimum(hx, 1)) * 0.7), 0.08) * front)
        return col

    corpo = [Blob(body, body_paint, 560, uv=1.3)]

    # coda sottile con un cuore grande
    path = np.concatenate((curve((0, 0.9, -0.95), (0.3, 0.5, -1.55), (1.05, 0.9, -1.25), 7), curve((1.05, 0.9, -1.25), (1.75, 1.3, -0.95), (1.55, 1.9, -0.75), 7)[1:]))
    coda = [Blob(chain(path, np.linspace(0.14, 0.085, len(path))), lambda P, N: mix(skin(P, N), CYAN, soft(0.3, np.abs((np.linalg.norm(P - V(0, 0.9, -0.95), axis=1) / 0.3) % 1 - 0.5), 0.1)), 260)]
    heart = [(0, 0.0), (0.42, 0.34), (0.5, 0.62), (0.36, 0.82), (0.16, 0.81), (0, 0.64), (-0.16, 0.81), (-0.36, 0.82), (-0.5, 0.62), (-0.42, 0.34)]
    A = frame((0.15, 0, 1), (-0.2, 1, 0))
    coda.append(Blob(plate((1.58, 1.82, -0.75), A, np.array(heart) * 1.02, 0.26, 0.1), lambda P, N: mix(PINK, rgb("FFB6EA"), (P[:, 1] - 2.2) / 0.5), 200, h=0.022, shade=False, ao=False))

    pieces = {
        "corpo": {"pivot": (0, 1.0, -0.35), "blobs": corpo},
        "testa": {"pivot": (0, 1.45, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.12, 1.0), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 1.98, -0.05), "neon": True, "blobs": neon},
        "coda": {"pivot": (0, 0.95, -0.95), "blobs": coda},
    }

    def sock(P, N):
        return mix(skin(P, N), PINK, soft(0.36, P[:, 1], 0.025))

    for d, side in ((-1, "S"), (1, "D")):
        for z, end in ((0.15, "A"), (-0.76, "P")):
            pieces[f"zampa{end}{side}"] = {"pivot": (d * 0.4, 0.76, z), "blobs": leg(d, z, sock, x=0.43, top=0.86, r=0.23, nail=CYAN, tris=150)}
    return pieces
