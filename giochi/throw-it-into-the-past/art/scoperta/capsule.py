#!/usr/bin/env python
"""Le sei capsule. Uso: python art/scoperta/capsule.py [1 ... 6]"""

import math
import sys

import numpy as np

from motore import Part, V, ball, bake, extrude, join, lathe, mix, move, ngon, rgb, rot, save, soft, torus, tube

R = 2.45  # raggio del guscio
DEG = math.pi / 180


def flat(c):
    c = rgb(c) if isinstance(c, str) else c
    return lambda P, N: np.tile(c, (len(P), 1))


def vert(lo, hi, a, b):
    """Sfumatura in altezza."""
    return lambda P, N: mix(rgb(lo), rgb(hi), (P[:, 1] - a) / (b - a))


def noise(P, f, seed=0):
    rng = np.random.default_rng(seed)
    out = np.zeros(len(P))
    for k in range(5):
        d = rng.normal(size=3)
        d /= np.linalg.norm(d)
        out += np.sin(P @ d * f * (1 + k * 0.4) + rng.uniform(0, 6.3) + 1.7 * np.sin(P @ np.roll(d, 1) * f * 0.7))
    return out / 5


def ang(P):
    return np.arctan2(P[:, 0], P[:, 2])


def shell(s, paint, seg=20, rings=6, turn=0.0, r=R, at=(0, 0, 0), wave=None, gloss=0.7, crease=50, point=0.0, **kw):
    """Meta' guscio (s=1 sopra, -1 sotto): fuori col labbro, e dentro una conca di luce che si vede all'apertura."""
    a = np.linspace(0, math.pi / 2, rings)
    out = [(r * math.cos(x), s * r * math.sin(x)) for x in a]
    inner = [(x * 0.87, y * 0.87) for x, y in out]
    skin = lathe([inner[0]] + out, seg, wave, turn)
    v, f = lathe(inner, seg, wave, turn)

    def painted(P, N):
        lip = soft(0.6, -np.abs(N[:, 1]), 0.1) * soft(0.14, np.abs(P[:, 1] - at[1]), 0.03)
        return mix(paint(P - at, N), rgb("FFE9A0"), lip)

    def glowing(P, N):
        return mix(rgb("FFFBD0"), rgb("FF8A1F"), (np.linalg.norm((P - at)[:, [0, 2]], axis=1) / (r * 0.87)) ** 1.6)

    def outside(c, n):
        return np.einsum("ij,ij->i", c - at, n) > 0.2 * r

    return [
        Part(move(skin, at), painted, gloss=gloss, crease=crease, hull=outside, **kw),
        Part(move((v, f[:, ::-1]), at), glowing, line=0, gloss=0, glow=0.85, uv=0.6),
    ]


def band(s, paint, y=0.2, h=0.17, r=R, **kw):
    """Fascia bombata sull'orlo del guscio."""
    return Part(move(torus(r, h, 20, 5, 1.15), (0, s * y, 0)), paint, **kw)


def meridians(paint, s, n=4, turn=45, w=0.15, r=R, at=(0, 0, 0)):
    out = []
    for k in range(n):
        a = np.linspace(0.05, math.pi / 2, 6)
        d = (turn + k * 360 / n) * DEG
        path = [(r * math.cos(x) * math.sin(d), s * r * math.sin(x), r * math.cos(x) * math.cos(d)) for x in a]
        out.append(Part(move(tube(path, [w] * 6, 5), at), paint, line=0.045))
    return out


def rivets(paint, n, y, r, size=0.13, turn=0):
    ms = []
    for k in range(n):
        d = (turn + k * 360 / n) * DEG
        ms.append(ball(size, (r * math.sin(d), y, r * math.cos(d)), 6, 4))
    return Part(join(*ms), paint, line=0, gloss=0.9)


def disc(z, r, depth, paint, seg=16, **kw):
    """Cilindro bombato che guarda avanti."""
    m = lathe([(0, 0), (r * 0.96, 0), (r, depth * 0.35), (r * 0.9, depth * 0.85), (r * 0.6, depth), (0, depth)], seg)
    return Part(move(m, (0, 0, z), rot("x", 90)), paint, **kw)


def flatx(loop, depth, paint, at=(0, 0, 0), r=None, bevel=0.07, back=False, **kw):
    return Part(move(extrude([loop], depth, bevel, back), at, r), paint, **kw)


GOLD = vert("E8860B", "FFE45C", -2.6, 2.6)
BRASS = vert("C97A16", "FFD65A", -2.6, 2.6)
SILVER = vert("8E9CDA", "F4F8FF", -2.6, 2.6)


def dial(z, hands=True):
    """Quadrante: ghiera d'ottone, faccia crema, tacche e due lancette grosse."""

    def face(P, N):
        x, y = P[:, 0], P[:, 1]
        rr, a = np.hypot(x, y), np.arctan2(x, y)
        col = mix(rgb("FFF6D8"), rgb("FFD98A"), rr / 0.8)
        tick = (np.abs(np.angle(np.exp(6j * a))) / 6 * rr < 0.045) & (rr > 0.52) & (rr < 0.7)
        col[tick] = rgb("5A2A10")
        return col

    parts = [disc(z, 1.0, 0.3, BRASS, gloss=0.9), disc(z + 0.22, 0.76, 0.14, face, line=0.035, gloss=0.3)]
    if hands:
        for deg, L in ((-35, 0.6), (55, 0.45)):
            loop = np.array([(-0.07, -0.08), (0.07, -0.08), (0.11, L * 0.7), (0, L), (-0.11, L * 0.7)])
            parts.append(flatx(loop, 0.08, flat("7A1F4C"), (0, 0, z + 0.4), rot("z", deg), 0.02, line=0.02))
        parts.append(Part(ball(0.11, (0, 0, z + 0.45), 10, 6), GOLD, line=0.025))
    return parts


def gear(r, tooth, n, thick, paint, **kw):
    """Ingranaggio ad anello, steso sul piano XZ."""
    a = np.arange(n * 4) * 2 * math.pi / (n * 4) + math.pi / (n * 4)
    rr = np.where((np.arange(n * 4) % 4) < 2, r + tooth, r)
    outer = np.stack((rr * np.cos(a), rr * np.sin(a)), 1)
    hole = ngon(n, r - 0.22)
    return Part(move(extrude([outer, hole], thick, 0.07), r=rot("x", -90)), paint, **kw)


# ---------- 1: ottone e legno ----------
def plain():
    def wood(P, N):
        a = ang(P) * 14 / (2 * math.pi)
        plank = np.floor(a)
        col = mix(rgb("B8561B"), rgb("E8893A"), (np.sin(plank * 7.3) * 0.5 + 0.5))
        col = mix(col, rgb("7A3210"), np.clip(noise(P * V(3, 0.6, 3), 2.5, 2) * 1.6, 0, 1) * 0.55)
        return mix(col, rgb("4A1C08"), soft(0.045, np.abs(a - np.round(a)), 0.015))

    top = [*shell(1, wood), band(1, BRASS), rivets(GOLD, 8, 0.2, R + 0.16, turn=22)]
    top += meridians(BRASS, 1)
    top += [Part(move(lathe([(0, 0), (0.62, 0), (0.55, 0.22), (0.25, 0.3), (0.2, 0.42), (0, 0.42)], 16), (0, 2.34, 0)), BRASS),
            Part(move(torus(0.26, 0.11, 16, 8), (0, 2.88, 0), rot("x", 90)), GOLD)]
    bottom = [*shell(-1, wood), band(-1, BRASS), rivets(GOLD, 8, -0.2, R + 0.16, turn=22)] + meridians(BRASS, -1)
    bottom += [Part(move(lathe([(0, -0.3), (0.7, -0.3), (0.95, 0), (0.6, 0.2), (0, 0.2)], 20), (0, -2.55, 0)), BRASS)]
    ring = [gear(2.62, 0.24, 12, 0.28, GOLD, gloss=0.8)]
    return dict(top=top, bottom=bottom, core=dial(2.28), ring=ring)


# ---------- 2: ambra ----------
def leaf_mask(P, cx, cy, deg, s):
    q = (P[:, :2] - (cx, cy)) @ rot("z", deg)[:2, :2] / s
    u, v = q[:, 0], q[:, 1]
    body = soft(1.0, np.abs(u) / np.maximum(0.55 * (1 - v * v) ** 1.0, 1e-3), 0.12) * (np.abs(v) < 0.98) * (P[:, 2] > 0)
    vein = np.maximum(soft(0.04, np.abs(u), 0.02), soft(0.05, np.abs(((v - np.abs(u) * 0.9) % 0.32) - 0.16), 0.02))
    return body, vein * body


def amber():
    def paint(P, N):
        h = np.abs(P[:, 1]) / R
        col = mix(rgb("FF5E00"), rgb("FFC21A"), h * 1.1 + noise(P, 1.6, 4) * 0.35)
        front = np.clip(N[:, 2], 0, 1)
        col = mix(col, rgb("FFF27A"), front**3 * 0.45)
        for cx, cy, d, s in ((-1.25, 1.2, 35, 0.95), (1.3, -1.15, -130, 0.95)):
            body, vein = leaf_mask(P, cx, cy, d, s)
            col = mix(col, rgb("2E8F3A"), body * 0.92)
            col = mix(col, rgb("B8F25A"), vein * 0.9)
        rng = np.random.default_rng(7)
        for _ in range(26):
            d = rng.normal(size=3)
            c = d / np.linalg.norm(d) * R
            r = rng.uniform(0.07, 0.17)
            dist = np.linalg.norm(P - c, axis=1)
            col = mix(col, rgb("FFFBD0"), soft(r, dist, 0.02) * (1 - soft(r * 0.6, dist + (P - c) @ V(0.3, -0.5, 0), 0.04)))
        return col

    def claws(s):
        out = []
        for d in (45, 135, 225, 315):
            a = d * DEG
            path = [((R + 0.2) * math.cos(x) * math.sin(a), s * (R + 0.2) * math.sin(x), (R + 0.2) * math.cos(x) * math.cos(a))
                    for x in np.linspace(0.02, 1.15, 7)]
            out.append(Part(tube(path, np.linspace(0.27, 0.07, 7), 6), GOLD, gloss=0.95))
        return out

    top = [*shell(1, paint, gloss=1.0), band(1, GOLD, gloss=0.9)] + claws(1)
    top += [Part(move(lathe([(0, 0), (0.5, 0), (0.42, 0.2), (0.16, 0.3), (0, 0.3)], 16), (0, 2.34, 0)), GOLD),
            Part(ball(0.3, (0, 2.82, 0), 14, 10), flat("FF7A00"), gloss=1.0)]
    bottom = [*shell(-1, paint, gloss=1.0), band(-1, GOLD, gloss=0.9)] + claws(-1)
    core = [disc(2.3, 0.82, 0.28, GOLD, gloss=0.9),
            flatx(ngon(8, 0.6, turn=22.5), 0.3, vert("E03A00", "FFB000", -0.6, 0.6), (0, 0, 2.66), bevel=0.15, gloss=1.0, crease=25),
            *[Part(ball(0.17, (0.86 * math.cos(a * DEG), 0.86 * math.sin(a * DEG), 2.5), 8, 6), GOLD) for a in (45, 135, 225, 315)]]
    drops = [ball(0.24, (2.78 * math.sin(a * DEG), 0, 2.78 * math.cos(a * DEG)), 8, 5, (1, 1.25, 1)) for a in range(30, 390, 60)]
    ring = [Part(torus(2.76, 0.1, 28, 5), GOLD), Part(join(*drops), flat("19C8B4"), line=0, gloss=1.0)]
    return dict(top=top, bottom=bottom, core=core, ring=ring)


# ---------- 3: cristallo ----------
def crystal(base, tip, r, paint, sides=6, **kw):
    base, tip = V(*base), V(*tip)
    d = tip - base
    L = np.linalg.norm(d)
    m = lathe([(0, 0), (r * 0.75, 0), (r, L * 0.68), (0, L)], sides)
    u = d / L
    x = np.cross(u, (0, 0, 1) if abs(u[2]) < 0.9 else (1, 0, 0))
    x /= np.linalg.norm(x)
    basis = np.stack((x, u, np.cross(x, u)), 1)
    return Part(move(m, base, basis), paint, crease=20, gloss=1.0, **kw)


def facet_paint(P, N):
    h = P[:, 1] / 6 + 0.5
    col = mix(rgb("FF5FD0"), rgb("29E0FF"), np.clip(h * 1.5 - 0.25, 0, 1))
    k = np.sin(N @ V(9.1, 5.3, 7.7)) * 0.5 + 0.5  # ogni faccetta il suo tono
    col = mix(col, rgb("B98BFF"), np.clip(k * 1.4 - 0.7, 0, 1))
    return mix(col, rgb("F4FFFF"), np.clip(1.6 * (0.35 - k), 0, 1))


def crystals():
    def spikes(s):
        out = []
        for d, lean, L, r in ((0, 0.0, 1.25, 0.5), (70, 0.6, 1.2, 0.36), (-75, 0.65, 1.3, 0.38), (150, 0.55, 0.8, 0.28), (-145, 0.5, 0.75, 0.25)):
            a = d * DEG
            u = V(math.sin(a) * lean, 1, math.cos(a) * lean)
            u /= np.linalg.norm(u)
            base = u * 2.15 * V(1, s, 1)
            out.append(crystal(base, base + u * L * V(1, s, 1), r, facet_paint))
        return out

    top = [*shell(1, facet_paint, seg=10, rings=4, crease=20, gloss=1.0), band(1, SILVER, gloss=1.0)]
    top += meridians(SILVER, 1, 5, 36, 0.11) + spikes(1)
    bottom = [*shell(-1, facet_paint, seg=10, rings=4, crease=20, gloss=1.0), band(-1, SILVER, gloss=1.0)]
    bottom += meridians(SILVER, -1, 5, 36, 0.11) + [crystal((0, -2.3, 0), (0, -3.0, 0), 0.55, facet_paint)]
    core = [flatx(ngon(8, 0.98, turn=22.5), 0.25, SILVER, (0, 0, 2.38), bevel=0.1, crease=30),
            crystal((0, 0, 2.4), (0, 0, 3.05), 0.72, vert("E0128C", "FF8AE0", -0.7, 0.7), sides=8, line=0.035)]
    gems = [crystal((2.6 * math.sin(a * DEG), 0, 2.6 * math.cos(a * DEG)), (3.15 * math.sin(a * DEG), 0, 3.15 * math.cos(a * DEG)), 0.24,
                    flat("35F0E0"), line=0.04) for a in range(30, 390, 60)]
    ring = [Part(torus(2.66, 0.11, 24, 6), SILVER, gloss=1.0)] + gems
    return dict(top=top, bottom=bottom, core=core, ring=ring)


# ---------- 4: cosmo ----------
def stars(col, P, n, size, seed):
    rng = np.random.default_rng(seed)
    for k in range(n):
        d = rng.normal(size=3)
        d /= np.linalg.norm(d)
        q = P - d * R
        s = size * rng.uniform(0.35, 1)
        if k % 4 == 0:  # stella a quattro punte
            s *= 2.6
            x = np.stack((np.cross(d, (0, 1, 0)), np.cross(d, np.cross(d, (0, 1, 0)))))
            x /= np.linalg.norm(x, axis=1)[:, None]
            a, b = np.abs(q @ x[0]), np.abs(q @ x[1])
            m = soft(1.0, (np.sqrt(a / s) + np.sqrt(b / s)) ** 2, 0.25) * (np.abs(q @ d) < 0.5)
        else:
            m = soft(s * 0.55, np.linalg.norm(q, axis=1), 0.025)
        col = mix(col, rgb("FFFFFF"), m)
    return col


def nebula(P, N):
    a = noise(P, 1.25, 11)
    col = mix(rgb("2A1290"), rgb("7A22E0"), a * 2 + 0.55)
    col = mix(col, rgb("FF3DB8"), np.clip(noise(P, 1.5, 12) * 3 - 0.25, 0, 1))
    col = mix(col, rgb("22C8FF"), np.clip(noise(P, 1.8, 13) * 3 - 0.45, 0, 1))
    col = mix(col, rgb("FFC8F8"), np.clip(noise(P, 2.6, 12) * 3 - 0.9, 0, 1))
    return stars(col, P, 60, 0.13, 5)


LILAC = vert("8A5CFF", "F0DCFF", -2.6, 2.6)


def planet_ring(r0, r1, paint, deg=(0, 0), thick=0.1, seg=28):
    loop = [(r0, -thick), (r1, -thick * 0.5), (r1 + thick * 0.6, 0), (r1, thick * 0.5), (r0, thick), (r0 - thick * 0.6, 0), (r0, -thick)]
    m = lathe(loop, seg)
    return Part(move(m, r=rot("z", deg[1]) @ rot("x", deg[0])), paint, gloss=0.7, glow=0.2, line=0.05)


def cosmic():
    def stripes(P, N):
        r = np.linalg.norm(P, axis=1)
        k = (r * 4.2) % 3
        col = np.where((k < 1)[:, None], rgb("FFD84A"), np.where((k < 2)[:, None], rgb("FF8FE0"), rgb("6FE8FF")))
        return col

    top = [*shell(1, nebula, seg=24, rings=7), band(1, LILAC, h=0.14)]
    top += [flatx(ngon(5, 0.55, 0.27), 0.3, GOLD, (0, 2.9, 0), bevel=0.11, gloss=0.9)]
    bottom = [*shell(-1, nebula, seg=24, rings=7), band(-1, LILAC, h=0.14)]
    core = [disc(2.34, 0.8, 0.25, LILAC, gloss=0.9),
            flatx(ngon(5, 0.8, 0.38), 0.34, vert("FF9A00", "FFF27A", -0.7, 0.7), (0, 0, 2.72), bevel=0.14, gloss=1.0)]
    ring = [planet_ring(2.62, 2.95, stripes, (14, -16))]
    moons = [(2.75, 1.5, 0.3, 0.36, "FF9A3C"), (-2.65, -1.55, 0.7, 0.3, "3DF0C0"), (-2.4, 1.9, -0.2, 0.22, "FFE45C")]
    wing = [planet_ring(2.72, 2.86, flat("FFE45C"), (-12, 28), 0.07)]
    wing += [Part(ball(r, (x, y, z), 14, 10), flat(c), gloss=0.9) for x, y, z, r, c in moons]
    return dict(top=top, bottom=bottom, core=core, ring=ring, wing=wing)


# ---------- 5: paradosso ----------
def paradox():
    def swirl(base, other, way, c=(0, 0, 0)):
        def paint(P, N):
            y = np.abs(P[:, 1])
            k = (ang(P) * 6 / (2 * math.pi) + way * y * 0.75) % 1
            col = mix(rgb(base), rgb(other), soft(0.22, np.abs(k - 0.5), 0.03))
            return mix(col, rgb("2A0A55"), soft(0.05, np.abs(np.abs(k - 0.5) - 0.22), 0.015))

        return paint

    PINK, TEAL = vert("D0109A", "FF7AD8", -2.6, 2.6), vert("00A8B8", "6FFFE8", -2.6, 2.6)
    zig = lambda s: (lambda t, r, y: 0.0 * t if r > R * 1.5 else s * np.where((np.round(t * 20 / (2 * math.pi)).astype(int) % 4) < 2, 0.0, 0.26) * (abs(y) < 0.01))
    # le due meta' non combaciano: sfalsate di lato, colori e spirali opposti
    top = [*shell(1, swirl("FF2FB4", "FFD23C", 1), at=V(0.28, 0, 0), wave=zig(1), r=2.35),
           Part(move(torus(2.35, 0.14, 24, 6), (0.28, 0.42, 0)), TEAL)]
    top += [flatx(np.array([(-0.55, 0.6), (0.55, 0.6), (0.08, 0), (0.55, -0.6), (-0.55, -0.6), (-0.08, 0)]), 0.34,
                  GOLD, (0.55, 2.72, 0), rot("z", -18), 0.1, gloss=0.9)]
    bottom = [*shell(-1, swirl("00D8C8", "8A45FF", -1), at=V(-0.28, 0, 0), wave=zig(1), r=2.35),
              Part(move(torus(2.35, 0.14, 24, 6), (-0.28, -0.42, 0)), PINK)]
    bottom += [crystal((-0.5, -2.1, 0), (-0.95, -3.0, 0), 0.4, PINK, sides=4)]

    def half(c0, s):
        a = np.linspace(-90, 90, 9) * DEG
        loop = np.concatenate((np.stack((s * 1.0 * np.cos(a), 1.0 * np.sin(a)), 1), [(0, 0.45), (s * 0.22, 0.15), (0, -0.2), (s * 0.18, -0.55)]))
        return loop

    face = lambda P, N: mix(rgb("FFFBEA"), rgb("FFD6F2"), np.hypot(P[:, 0], P[:, 1]))
    core = []
    for s, dy, col, z in ((-1, 0.17, PINK, 2.42), (1, -0.17, TEAL, 2.34)):
        core.append(flatx(half(col, s), 0.3, col, (s * 0.08, dy, z), bevel=0.1, gloss=0.9))
        core.append(flatx(half(col, s) * 0.68, 0.14, face, (s * 0.1, dy, z + 0.2), bevel=0.04, line=0.03))
        core.append(flatx(np.array([(-0.07, 0), (0.07, 0), (0.1, 0.4), (0, 0.55), (-0.1, 0.4)]), 0.08, flat("35125E"),
                          (s * 0.34, dy, z + 0.33), rot("z", s * 60), 0.02, line=0.02))
    ring = [Part(move(torus(2.72, 0.17, 20, 8, arc=(12, 168)), (0, 0.18, 0)), PINK, gloss=1.0),
            Part(move(torus(2.72, 0.17, 20, 8, arc=(192, 348)), (0, -0.18, 0)), TEAL, gloss=1.0)]
    wing = []
    for s, col, dy, c2 in ((-1, PINK, 0.45, TEAL), (1, TEAL, -0.45, PINK)):
        a = np.linspace(-62, 62, 14) * DEG
        outer = np.stack((s * 3.05 * np.cos(a), 3.05 * np.sin(a)), 1)
        inner = np.stack((s * (2.62 - 0.3 * (1 - np.cos(a[::-1] * 1.45))) * np.cos(a[::-1]), 2.62 * np.sin(a[::-1])), 1)
        wing.append(flatx(np.concatenate((outer, inner)), 0.26, col, (0, dy, -0.5), bevel=0.1, gloss=1.0))
        wing.append(flatx(ngon(4, 0.34), 0.22, c2, (s * 2.75, dy - s * 0.05 + 1.95 * -s, 0.1), bevel=0.08, gloss=1.0))
    return dict(top=top, bottom=bottom, core=core, ring=ring, wing=wing)


# ---------- 6: eclisse ----------
def eclipse():
    def sun(P, N):
        h = np.abs(P[:, 1]) / R
        col = mix(rgb("0C0230"), rgb("34106E"), noise(P, 1.3, 21) * 1.5 + 0.4)
        crack = soft(0.045, np.abs(noise(P, 1.7, 22)), 0.02)
        col = mix(col, rgb("FF7A00"), soft(0.13, np.abs(noise(P, 1.7, 22)), 0.08) * 0.75)
        col = mix(col, rgb("FFF08A"), crack)
        flame = 0.17 + 0.17 * np.abs(np.sin(ang(P) * 6)) ** 2
        col = mix(col, rgb("FF9A00"), soft(flame, h, 0.02))
        return mix(col, rgb("FFE45C"), soft(flame * 0.7, h, 0.02))

    RUBY = vert("B00048", "FF5A8A", -0.8, 0.8)

    def crown():
        out = []
        for k in range(8):
            a = k * 45 * DEG
            u = V(math.sin(a), 0, math.cos(a))
            L = 3.0 if k % 2 == 0 else 2.65
            path = [u * 1.55 + V(0, 1.88, 0), u * 1.78 + V(0, 2.3, 0), u * (1.9 if k % 2 == 0 else 1.8) + V(0, L, 0)]
            out.append(Part(tube(path, [0.3, 0.19, 0.05], 5), GOLD, gloss=1.0))
            if k % 2 == 0:
                out.append(Part(ball(0.17, path[-1] + V(0, 0.08, 0), 6, 4), flat("FFF6B0"), glow=0.6, line=0.035))
        out.append(Part(move(torus(1.6, 0.2, 20, 6), (0, 1.9, 0)), GOLD, gloss=1.0))
        return out

    top = [*shell(1, sun, gloss=0.9), band(1, GOLD, gloss=1.0, h=0.2)] + crown()
    top += [Part(ball(0.42, (0, 2.62, 0), 14, 10), RUBY, gloss=1.0)]
    bottom = [*shell(-1, sun, gloss=0.9), band(-1, GOLD, gloss=1.0, h=0.2), rivets(flat("FF3D7A"), 10, -0.22, R + 0.2, 0.15, 18)]
    bottom += [Part(move(lathe([(0, -0.35), (0.3, -0.3), (0.95, 0), (0.55, 0.25), (0, 0.25)], 20), (0, -2.6, 0)), GOLD, gloss=1.0)]
    black = lambda P, N: mix(rgb("0E0426"), rgb("4A1A90"), np.hypot(P[:, 0], P[:, 1]) / 0.7)
    core = [flatx(ngon(12, 1.3, 0.92), 0.22, vert("FF8A00", "FFF27A", -1.2, 1.2), (0, 0, 2.4), bevel=0.08, gloss=1.0),
            disc(2.4, 0.86, 0.32, GOLD, gloss=1.0),
            disc(2.66, 0.62, 0.16, black, line=0.035, gloss=1.0),
            Part(move(torus(0.36, 0.06, 20, 6, arc=(150, 330)), (0, 0, 2.84), rot("x", 90)), flat("FFF6B0"), line=0, glow=0.9)]
    ring = [gear(2.66, 0.24, 12, 0.24, GOLD, gloss=1.0, line=0),
            Part(join(*[ball(0.2, (2.6 * math.sin(a * DEG), 0.2, 2.6 * math.cos(a * DEG)), 6, 4) for a in range(30, 390, 60)]),
                 flat("FF3D7A"), line=0, gloss=1.0)]
    # la corona del sole nero: un sole di raggi dietro tutto
    def rays(n, long, short, base, turn, z, paint, **kw):
        a = np.radians(turn) + np.arange(n * 4) * 2 * math.pi / (n * 4)
        rr = np.array([long, base, short, base])[np.arange(n * 4) % 4]
        outer = np.stack((rr * np.cos(a), rr * np.sin(a)), 1)
        return Part(move(extrude([outer, ngon(n, 2.0)], 0.16, 0.06, back=False), (0, 0.1, z)), paint, **kw)

    wing = [rays(8, 3.45, 2.8, 2.35, 90, -2.0, vert("FF6A00", "FFD83A", -3.7, 3.7), gloss=0.5, glow=0.35),
            rays(8, 2.75, 2.55, 2.25, 112.5, -1.8, flat("FFF59A"), glow=0.6, line=0)]
    for s in (-1, 1):
        for i, (deg, L) in enumerate(((50, 3.0), (20, 3.4), (-10, 2.8))):
            # ali di lancette: asta, rombo vicino alla punta, punta netta
            loop = np.array([(0, -0.16), (L * 0.55, -0.13), (L * 0.68, -0.42), (L * 0.82, -0.13), (L, 0),
                             (L * 0.82, 0.13), (L * 0.68, 0.42), (L * 0.55, 0.13), (0, 0.16)])
            d = deg if s > 0 else 180 - deg
            if s < 0:
                loop = loop * (1, -1)
            paint = vert("FFA000", "FFF59A", -2.2, 3.4)
            wing.append(flatx(loop, 0.18, paint, (s * 1.6, 0.2, -0.9 - i * 0.14), rot("z", d), 0.07, gloss=1.0))
        wing.append(Part(ball(0.34, (s * 2.55, 0.35, -0.6), 12, 8), RUBY, gloss=1.0))
    return dict(top=top, bottom=bottom, core=core, ring=ring, wing=wing)


MAKE = [plain, amber, crystals, cosmic, paradox, eclipse]

if __name__ == "__main__":
    for r in [int(a) for a in sys.argv[1:]] or range(1, 7):
        pieces = {f"cap{r}_{k}": v for k, v in MAKE[r - 1]().items()}
        save(f"capsule_{r}", *bake(pieces))
