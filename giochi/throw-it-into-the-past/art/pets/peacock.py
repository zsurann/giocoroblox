"""FORTUNE PEACOCK, il premio rarissimo della ruota (pal_peacock). Tratto unico: la coda e' una ruota della fortuna."""

import numpy as np

from lib import Blob, V, chain, curve, ell, mix, ray, rgb, soft
from parts import Slab, Tube, cheeks, eyes, feathers, flat, hide_lids, spot

OSSATURA = "uccello"
MOSSE = {"velocita": 0.9, "peso": 1.1, "extra": 0.2, "coda": "ventaglio"}
SKIN, SKIN_D = rgb("5236F5"), rgb("3318B8")
AQUA, AZURE = rgb("14C9B4"), rgb("2C8DF2")
GOLD, GOLD_L, ORANGE = rgb("FFB81E"), rgb("FFE57A"), rgb("FF8A1F")
WHITE, INK, NIGHT, CYAN = rgb("FFFFFF"), rgb("22103A"), rgb("231A8C"), rgb("35F5E6")
# gli spicchi della ruota, da sinistra a destra, con la gemma in punta
SLICES = [("FFB81E", "FF1F4B"), ("2C8DF2", "14F0FF"), ("FF4FA8", "A020FF"), ("35D32F", "FFE11F"),
          ("8A3FF0", "FF2FB0"), ("FF8A1F", "1F8CFF"), ("14C9B4", "8A3FF0"), ("FF3B4E", "18E060")]

HUB = V(0, 1.3, -0.92)
TILT = np.radians(9)  # il ventaglio si appoggia un poco indietro
A = np.array(((1, 0, 0), (0, np.cos(TILT), -np.sin(TILT)), (0, np.sin(TILT), np.cos(TILT))))
R, STEP = 2.3, 30


def at(deg, r, lift=0.0):
    a = np.radians(deg)
    return HUB + r * (np.sin(a) * A[0] + np.cos(a) * A[1]) + lift * A[2]


def skin(P, N):
    return mix(flat(SKIN)(P, N), SKIN_D, np.clip((-P[:, 2] - 0.1) / 1.3, 0, 1) * 0.6)


def petal(deg, color, thick):
    color = rgb(color)
    shape = [(0.22, -15), (R * 0.75, -15.4), (R * 0.93, -14.2), (R * 1.01, -9), (R * 1.05, -4), (R * 1.11, 0),
             (R * 1.05, 4), (R * 1.01, 9), (R * 0.93, 14.2), (R * 0.75, 15.4), (0.22, 15)]
    outline = [(r * np.sin(np.radians(deg + d)), r * np.cos(np.radians(deg + d))) for r, d in shape]

    def paint(P, N):
        q = (P - HUB) @ A.T
        x, y = q[:, 0], q[:, 1]
        r = np.hypot(x, y)
        d = (np.degrees(np.arctan2(x, y)) - deg + 180) % 360 - 180
        col = mix(color * 0.72, color, (r - 0.6) / 1.1)
        col = mix(col, mix(color, WHITE, 0.45), soft(0.035, np.abs(((r + np.abs(d) * 0.022) / 0.27) % 1 - 0.5) * 0.27, 0.02) * 0.55)  # barbe
        side = r * np.sin(np.radians(np.clip(15 - np.abs(d), 0, 90)))  # distanza dal bordo dello spicchio
        rim = np.minimum(side, R * (1.11 - 0.006 * np.abs(d) - 0.00013 * d * d) - r)
        col = mix(col, GOLD_L, soft(0.075, rim, 0.02))
        # occhio di pavone: oro, notte, turchese, pupilla, luce
        e = np.radians(deg)
        u = (x - R * 0.79 * np.sin(e)) * np.cos(e) - (y - R * 0.79 * np.cos(e)) * np.sin(e)
        w = (x - R * 0.79 * np.sin(e)) * np.sin(e) + (y - R * 0.79 * np.cos(e)) * np.cos(e)
        eye = np.hypot(u / 0.37, w / 0.45)
        col = mix(col, GOLD, soft(1.0, eye, 0.05))
        col = mix(col, GOLD_L, soft(0.07, np.abs(eye - 0.89), 0.03))
        col = mix(col, NIGHT, soft(0.74, eye, 0.05))
        col = mix(col, CYAN, soft(1.0, np.hypot(u / 0.2, (w + 0.04) / 0.23), 0.1))
        col = mix(col, INK, soft(1.0, np.hypot(u / 0.11, (w + 0.07) / 0.12), 0.12))
        return mix(col, WHITE, soft(1.0, np.hypot((u + 0.08) / 0.075, (w - 0.05) / 0.075), 0.2))

    s = Slab(HUB, A, outline, thick, paint, uv=1.1)
    s.exact = False  # da lontano si sfoltisce: otto lastre intere sfondano i 1.200 triangoli
    return s


def gem(deg, color):
    """Gemma sfaccettata nel suo castone d'oro, sulla punta della penna."""
    color = rgb(color)
    c = at(deg, R * 1.13)
    a = np.radians(deg)
    B = np.array((np.cos(a) * A[0] - np.sin(a) * A[1], np.sin(a) * A[0] + np.cos(a) * A[1], A[2]))

    def paint(P, N):
        q = (P - c) @ B.T
        x, y = q[:, 0], q[:, 1]
        r = np.abs(x) / 0.21 + np.abs(y) / 0.28
        col = mix(np.tile(GOLD, (len(P), 1)), color, soft(0.74, r, 0.05))
        col = mix(col, color * 0.65, soft(0.74, r, 0.05) * ((x * 1.3 - y) > 0.02))
        return mix(col, WHITE, soft(1.0, np.hypot((x + 0.035) / 0.035, (y - 0.05) / 0.055), 0.25))

    s = Slab(c, B, [(0, -0.29), (0.22, 0), (0, 0.29), (-0.22, 0)], 0.2, paint, uv=1.4)
    s.exact = False  # troppo piccola per vedersi da lontano
    return s


def fan():
    out = []
    for i, (color, stone) in enumerate(SLICES):
        deg = (i - 3.5) * STEP
        out += [petal(deg, color, 0.11 if i % 2 else 0.14), gem(deg, stone)]
    for i in range(9):  # i pioli della ruota, fra uno spicchio e l'altro
        c = at((i - 4) * STEP, R * 0.89, 0.03)
        out.append(Blob(ell(c, (0.11, 0.11, 0.11)), lambda P, N, c=c: mix(GOLD, WHITE, soft(0.06, np.linalg.norm(P - c - V(-0.05, 0.06, 0.08), axis=1), 0.04)), 30, line=0.03, h=0.02))
    out.append(Blob(ell(HUB + V(0, 0, 0.12), (0.5, 0.5, 0.28)), flat(GOLD), 90))
    return out


def pezzi():
    head = ell((0, 2.0, 0.1), (1.06, 0.91, 0.91))
    for d in (-1, 1):
        head = head.add(ell((d * 0.54, 1.68, 0.4), (0.5, 0.35, 0.45)), 0.22)

    def head_paint(P, N):
        col = skin(P, N)
        for d in (-1, 1):  # mascherina chiara da pavone
            col = spot(col, P, (d * 0.54, 2.08), 0.49, 0.54, rgb("A9F7EC"), 0.12, 0.25)
        col = spot(col, P, (0, 2.68), 0.17, 0.2, AQUA, 0.3, 0.4)
        return cheeks(col, P, 0.77, 1.6, rx=0.23, ry=0.14)

    open_eyes, lids = eyes(head, 0.52, 2.06, head_paint, rx=0.34, ry=0.41, iris=("0E3FA8", "17E6D2"))

    def beak_paint(P, N):
        col = mix(GOLD, ORANGE, (1.75 - P[:, 1]) / 0.4)
        col = mix(col, WHITE, soft(0.08, np.hypot(P[:, 0] + 0.07, (P[:, 1] - 1.8) * 1.6), 0.07) * 0.8)
        for d in (-1, 1):
            col = mix(col, ORANGE * 0.55, soft(0.03, np.hypot(P[:, 0] - d * 0.09, P[:, 1] - 1.79), 0.015))
        return col

    upper = chain([(0, 1.72, 0.86), (0, 1.69, 1.18), (0, 1.54, 1.38)], [0.24, 0.14, 0.035])
    lower = chain([(0, 1.54, 0.9), (0, 1.45, 1.14)], [0.14, 0.045])
    testa = [Blob(head, head_paint, 870, uv=1.4, front=True)] + open_eyes
    testa += [Blob(lower, flat(rgb("E0620A")), 90, h=0.022), Blob(upper, beak_paint, 200, uv=1.5, h=0.022)]

    # coroncina: tre piume d'oro con la sfera in cima
    extra = [Blob(ell((0, 2.87, 0.08), (0.34, 0.11, 0.3)), flat(GOLD), 100, h=0.022)]
    for x, y, stone in ((-0.46, 3.38, "FF4FA8"), (0, 3.56, "35F5E6"), (0.46, 3.38, "FF4FA8")):
        stone = rgb(stone)
        extra.append(Tube(curve((x * 0.25, 2.86, 0.08), (x * 0.45, 3.2, 0.14), (x, y, 0.16), 7), np.linspace(0.075, 0.045, 7), flat(GOLD), sides=6))
        c = V(x, y + 0.06, 0.16)

        def ball(P, N, c=c, stone=stone):
            col = mix(np.tile(GOLD, (len(P), 1)), stone, soft(0.1, np.linalg.norm(P - c - V(0, 0, 0.15), axis=1), 0.015))
            return mix(col, WHITE, soft(0.05, np.linalg.norm(P - c - V(-0.07, 0.08, 0.12), axis=1), 0.025))

        extra.append(Blob(ell(c, (0.165, 0.165, 0.165)), ball, 64, uv=1.6, h=0.02))

    body = ell((0, 0.88, -0.1), (0.7, 0.66, 0.66)).add(ell((0, 1.3, 0), (0.53, 0.42, 0.49)), 0.3)

    def body_paint(P, N):
        col = skin(P, N)
        x, y = P[:, 0], P[:, 1]
        belly = np.hypot(x / 0.54, (y - 0.95) / 0.66)
        chest = mix(AQUA, rgb("8CFFE9"), (0.95 - y) / 0.5)
        for row, yy in enumerate((1.16, 0.95, 0.74, 0.53)):  # piumette a squame
            u = ((x / 0.22 + row * 0.5) % 1 - 0.5) * 0.22
            chest = mix(chest, AZURE, soft(0.022, np.abs(y - (yy + u * u * 6 - 0.05)), 0.014) * (np.abs(x) < 0.45) * 0.8)
        return np.where(((belly < 1.0) & (P[:, 2] > 0))[:, None], chest, col)

    corpo = [Blob(body, body_paint, 370, uv=1.2)]
    # collana e clessidra d'oro, appoggiate sul petto
    z = float(ray(body, (0, 0.85, 0), (0, 0, 1))[2]) + 0.09
    neck = [ray(body, (0, y, 0), (np.sin(t), 0, np.cos(t))) for t, y in zip(np.radians((-80, -55, -28, 0, 28, 55, 80)), (1.34, 1.24, 1.13, 1.08, 1.13, 1.24, 1.34))]
    neck[3] = V(0, 1.06, z)
    corpo.append(Tube(neck, [0.05] * 7, flat(GOLD), sides=6, line=0.025))

    def glass(P, N):
        col = mix(np.tile(rgb("D9FBFF"), (len(P), 1)), ORANGE, soft(0.73, P[:, 1], 0.02))
        col = mix(col, GOLD_L, soft(0.03, np.abs(P[:, 1] - 0.93), 0.02) * (P[:, 1] < 0.96))
        return mix(col, WHITE, soft(0.035, np.abs(P[:, 0] + 0.08), 0.02) * (P[:, 2] > z))

    corpo.append(Blob(chain([(0, 0.98, z), (0, 0.83, z), (0, 0.68, z)], [0.14, 0.04, 0.14]), glass, 150, uv=2.0, line=0.025, h=0.016))
    for y in (1.05, 0.61):
        corpo.append(Blob(ell((0, y, z), (0.21, 0.065, 0.19)), flat(GOLD), 70, uv=1.4, line=0.025, h=0.016))

    def ala(d):
        root = (d * 0.55, 1.22, -0.12)
        return [Blob(ell((d * 0.66, 1.18, -0.12), (0.24, 0.27, 0.19)), flat(AZURE), 90)] + feathers(d, root, AZURE, rgb("5CFFE4"), size=0.68, sweep=0.45, n=3, tris=80)

    def zampa(d):
        x = d * 0.36
        s = chain([(x, 0.55, 0.0), (x, 0.13, 0.08)], [0.14, 0.12])
        for dx, dz in ((-0.2, 0.42), (0.02, 0.5), (0.24, 0.4)):
            s = s.add(chain([(x, 0.12, 0.08), (x + d * dx, 0.09, 0.08 + dz)], [0.12, 0.085]), 0.06)
        s = s.add(chain([(x, 0.12, 0.08), (x, 0.09, -0.22)], [0.11, 0.08]), 0.05)
        return [Blob(s.floor(0), lambda P, N: mix(ORANGE, GOLD, P[:, 1] / 0.3), 220, h=0.022)]

    return {
        "corpo": {"pivot": (0, 0.6, -0.05), "blobs": corpo},
        "testa": {"pivot": (0, 1.38, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.06, 0.8), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 2.85, 0.08), "blobs": extra},
        "alaS": {"pivot": (-0.6, 1.22, -0.12), "blobs": ala(-1)},
        "alaD": {"pivot": (0.6, 1.22, -0.12), "blobs": ala(1)},
        "coda": {"pivot": (0, 1.2, -0.65), "blobs": fan()},
        "zampaS": {"pivot": (-0.34, 0.5, 0.0), "blobs": zampa(-1)},
        "zampaD": {"pivot": (0.34, 0.5, 0.0), "blobs": zampa(1)},
    }
