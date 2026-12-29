"""SNOWBALL, il cucciolo di mammut. Ossatura quadrupede; tratto unico: ciuffo di neve con cristalli, proboscide in su."""

from numpy import linspace

from lib import Blob, V, chain, curve, ell, mix, rgb, soft
from parts import WHITE, Tube, cheeks, crystal, ear, eyes, fade, hide_lids, leg, spot, tail, tuft

OSSATURA = "quadrupede"
MOSSE = {"velocita": 0.85, "peso": 1.4}  # pesante e calmo
FUR, FUR_D, FUR_L = rgb("4FC3FF"), rgb("2A86E0"), rgb("B8F1FF")
PINK = rgb("FF7FB0")


def skin(P, N):
    return fade(FUR_D, FUR, (0, 0.2, -1.2), (0, 1.9, 0.3))(P, N)


def pezzi():
    head = ell((0, 1.96, 0.5), (1.06, 0.97, 0.9))
    for d in (-1, 1):
        head = head.add(ell((d * 0.5, 1.65, 0.85), (0.5, 0.38, 0.46)), 0.2)

    def head_paint(P, N):
        col = skin(P, N)
        col = spot(col, P, (0, 1.7), 0.42, 0.42, FUR_L, 0.6, 0.9)  # radice della proboscide
        return cheeks(col, P, 0.7, 1.68, 0.22, 0.14, front=0.7)

    open_eyes, lids = eyes(head, 0.52, 2.12, head_paint, rx=0.32, ry=0.39, start_z=0.5, iris=("14407A", "2FA8FF"))
    testa = [Blob(head, head_paint, 1100, uv=1.3, front=True)] + open_eyes
    for d in (-1, 1):
        testa.append(ear("tondo", d, (d * 0.9, 1.96, 0.2), skin, PINK, size=0.95, tris=200))
        tusk = curve((d * 0.4, 1.52, 1.18), (d * 0.68, 0.98, 1.68), (d * 0.82, 1.45, 2.0), 11)  # affusolata fino alla punta
        testa.append(Tube(tusk, linspace(0.135, 0.016, 11), lambda P, N: mix(rgb("FFE9B8"), WHITE, (P[:, 2] - 1.2) / 0.7), sides=10))
    testa.append(tuft((0, 2.88, 0.52), 0.36, WHITE, 260))
    for x, h, lean in ((-0.42, 0.42, -0.24), (0.44, 0.36, 0.26)):
        testa.append(crystal((x, 2.7, 0.55), (x + lean, 2.8 + h, 0.55), 0.13, rgb("39D5FF"), tris=40))

    trunk_path = [(0, 1.82, 1.25), (0, 1.45, 1.62), (0, 1.0, 1.72), (0.08, 0.72, 1.95), (0.2, 0.82, 2.2), (0.26, 1.02, 2.24)]
    trunk = chain(trunk_path, [0.34, 0.25, 0.19, 0.165, 0.15, 0.14])

    def trunk_paint(P, N):
        col = skin(P, N)
        col = mix(col, FUR_D, ((abs((P[:, 1] / 0.16) % 1 - 0.5) < 0.09) & (P[:, 1] < 1.45) & (P[:, 2] < 2.05)) * 0.5)  # pieghe
        return mix(col, PINK, ((P - V(0.27, 1.08, 2.25)) ** 2).sum(1) < 0.012)

    body = ell((0, 1.2, -0.38), (0.98, 0.92, 1.12)).add(ell((0, 1.45, 0.15), (0.8, 0.75, 0.6)), 0.3)

    def body_paint(P, N):
        col = skin(P, N)
        col = mix(col, FUR_L, (0.75 - P[:, 1]) / 0.45)  # pancia chiara
        for x, y, z, r in ((-0.55, 1.95, -0.5, 0.15), (0.3, 2.08, -0.85, 0.2), (0.7, 1.75, -0.2, 0.11), (-0.35, 1.9, -1.2, 0.12), (-0.95, 1.35, -0.6, 0.1)):
            col = mix(col, WHITE, soft(r, ((P - V(x, y, z)) ** 2).sum(1) ** 0.5, 0.04))  # fiocchi di neve sulla schiena
        return col

    corpo = [Blob(body, body_paint, 700)]

    path = curve((0, 1.35, -1.38), (0, 1.2, -1.85), (0, 0.78, -1.75), 7)
    coda = [tail(path, 0.14, 0.08, skin, 120), tuft((0, 0.7, -1.72), 0.2, WHITE, 110)]

    pieces = {
        "corpo": {"pivot": (0, 1.0, -0.35), "blobs": corpo},
        "testa": {"pivot": (0, 1.55, 0.25), "blobs": testa},
        "palpebre": {"pivot": (0, 2.12, 1.2), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 1.78, 1.25), "blobs": [Blob(trunk, trunk_paint, 420, h=0.024)]},
        "coda": {"pivot": (0, 1.32, -1.4), "blobs": coda},
    }
    for d, side in ((-1, "S"), (1, "D")):
        for z, end in ((0.45, "A"), (-0.98, "P")):
            pieces[f"zampa{end}{side}"] = {"pivot": (d * 0.58, 0.8, z), "blobs": leg(d, z, skin, x=0.6, top=0.9, r=0.33, tris=200)}
    return pieces
