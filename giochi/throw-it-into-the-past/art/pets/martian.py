"""ZIP, il marziano (pal_martian). Ossatura umanoide; tratto unico: tre occhioni e il disco volante portato come una ciambella."""

import numpy as np

from lib import INK, Blob, Patch, V, chain, curve, ell, frame, mix, normals, ray, rgb, soft
from parts import _eye_paint, _lid_paint, arm, cheeks, eyes, fade, flat, hide_lids, mouth

OSSATURA = "umanoide"
MOSSE = {"velocita": 1.15, "peso": 0.8}
LIME, LIME_D, LIME_L = rgb("93EE2C"), rgb("3FA81E"), rgb("D2FF6B")
CORAL, CORAL_D, WHITE, SUN = rgb("FF5436"), rgb("C91F3C"), rgb("FFFFFF"), rgb("FFE22E")


def skin(P, N):
    col = mix(np.tile(LIME, (len(P), 1)), LIME_D, np.clip(-N[:, 2], 0, 1) * 0.6)
    return mix(col, LIME_L, np.clip(N[:, 1], 0, 1) ** 2 * 0.65)


def pezzi():
    head = ell((0, 2.08, 0.08), (1.3, 0.8, 0.94)).add(ell((0, 2.45, 0.06), (0.82, 0.64, 0.74)), 0.3)

    def head_paint(P, N):
        col = skin(P, N)
        for x, y, z, r in ((-0.75, 2.75, -0.2, 0.2), (0.95, 2.3, -0.5, 0.24), (-0.4, 2.4, -0.75, 0.17), (0.3, 2.9, -0.35, 0.13), (-1.1, 2.0, -0.35, 0.14)):
            col = mix(col, LIME_D, soft(1.0, np.linalg.norm(P - V(x, y, z), axis=1) / r, 0.15) * 0.8)
        col = cheeks(col, P, 0.93, 1.73, rx=0.23, ry=0.14, color=rgb("FF4FA0"), front=0.3)
        return mouth(col, P, 1.76, w=0.33, depth=0.24, front=0.6)

    iris = ("0E6B3A", "2FE39A")
    occhi, lids = eyes(head, 0.64, 2.09, head_paint, rx=0.35, ry=0.42, iris=iris, forward=0.4)
    c = ray(head, (0, 2.68, 0.1), (0, 0, 1))  # terzo occhio in fronte
    A = frame(normals(head, c[None])[0] * 0.6 + V(0, 0, 0.4))
    occhi.append(Patch(head, c, A, 0.25, 0.28, _eye_paint(c, A, 0.25, 0.28, 0, rgb(iris[0]), rgb(iris[1])), uv=2.4))
    lids.append(Patch(head, c, A, 0.275, 0.305, _lid_paint(c, A, 0.275, 0.305, head_paint), lift=0.028, rings=4, seg=22, shade=True))
    lids[-1].nsdf = head
    testa = [Blob(head, head_paint, 1150, uv=1.5, front=True)] + occhi

    def suit(P, N):
        col = mix(np.tile(WHITE, (len(P), 1)), rgb("C9D4FF"), soft(1.1, P[:, 1], 0.3))
        return mix(col, CORAL, soft(0.08, np.abs(P[:, 0]), 0.01) * (P[:, 2] > 0))

    disc = ell((0, 0.82, 0), (1.22, 0.27, 1.16)).add(ell((0, 0.96, 0), (0.86, 0.24, 0.82)), 0.1)

    def disc_paint(P, N):
        r = np.hypot(P[:, 0] / 1.22, P[:, 2] / 1.16)
        col = mix(np.tile(CORAL, (len(P), 1)), CORAL_D, soft(0.78, P[:, 1], 0.2))
        col = mix(col, WHITE, soft(0.045, np.abs(r - 0.76), 0.012) * (P[:, 1] > 0.85))
        a = np.arctan2(P[:, 0], P[:, 2])
        cell = (a / (2 * np.pi) * 10) % 1 - 0.5
        d = np.hypot(cell * 2 * np.pi / 10 * 1.2, P[:, 1] - 0.82)
        col = mix(col, INK, soft(0.14, d, 0.012) * (r > 0.8))
        col = mix(col, SUN, soft(0.11, d, 0.012) * (r > 0.8))
        return mix(col, WHITE, soft(0.045, np.hypot(cell * 0.75 + 0.03, P[:, 1] - 0.85), 0.01) * (r > 0.8))

    corpo = [Blob(ell((0, 1.14, 0), (0.6, 0.55, 0.52)), suit, 340), Blob(disc, disc_paint, 800, uv=1.5, h=0.024)]

    def braccio(d):
        return arm(d, skin, (d * 0.42, 1.3, 0.12), (d * 1.12, 1.48, 0.28), (d * 1.48, 1.3, 0.45), r=0.17, tris=150, nail=SUN)

    def zampa(d):
        leg = chain([(d * 0.43, 0.78, 0.04), (d * 0.46, 0.22, 0.1)], [0.22, 0.2]).add(ell((d * 0.48, 0.19, 0.24), (0.33, 0.22, 0.45)), 0.1).floor(0.0)

        def paint(P, N):
            col = mix(skin(P, N), CORAL, soft(0.44, P[:, 1], 0.015))
            return mix(col, WHITE, soft(0.045, np.abs(P[:, 1] - 0.44), 0.01) + soft(0.07, P[:, 1], 0.012))

        return [Blob(leg, paint, 260, h=0.022)]

    # ponte nascosto nella testa: le due antenne sono un pezzo solo
    extra = [Blob(chain([(-0.42, 2.85, 0.02), (0.42, 2.85, 0.02)], [0.09, 0.09]), skin, 40, line=0, h=0.02)]
    for d in (-1, 1):
        path = curve((d * 0.42, 2.85, 0.02), (d * 0.55, 3.3, 0.02), (d * 0.9, 3.25, 0.05), 7)
        extra.append(Blob(chain(path, np.linspace(0.1, 0.065, 7)), skin, 100, line=0.032, h=0.018))
        tip = path[-1]
        extra.append(Blob(ell(tip, (0.19, 0.19, 0.18)), lambda P, N, tip=tip: mix(mix(np.tile(CORAL, (len(P), 1)), SUN, (P[:, 1] - tip[1]) / 0.16), WHITE, soft(1.0, np.linalg.norm(P - tip - (-0.07, 0.07, 0.15), axis=1) / 0.075, 0.2)), 130, line=0.034, h=0.016))

    return {
        "corpo": {"pivot": (0, 0.82, 0), "blobs": corpo},
        "testa": {"pivot": (0, 1.45, 0.02), "blobs": testa},
        "palpebre": {"pivot": (0, 2.1, 0.9), "blobs": lids, "hide": hide_lids(lids, head)},
        "extra": {"pivot": (0, 2.85, 0.02), "blobs": extra},
        "braccioS": {"pivot": (-0.45, 1.3, 0.12), "blobs": braccio(-1)},
        "braccioD": {"pivot": (0.45, 1.3, 0.12), "blobs": braccio(1)},
        "zampaS": {"pivot": (-0.43, 0.75, 0.04), "blobs": zampa(-1)},
        "zampaD": {"pivot": (0.43, 0.75, 0.04), "blobs": zampa(1)},
    }
