#!/usr/bin/env python
"""I pezzi dell'Owner, "Il Signore del Tempo". Uso: python art/owner/pezzi.py  ->  art/owner/out/owner.glb
Coordinate Roblox in stud, per un avatar alto 5; ogni pezzo e' attorno al suo perno. Si guarda da dietro (+Z)."""

import math

import bpy
import numpy as np

from motore import Part, V, ball, bake, extrude, join, lathe, mix, move, ngon, rgb, rot, save, soft, torus, tube

D = math.pi / 180


def flat(c):
    return lambda P, N: np.tile(rgb(c), (len(P), 1))


def vert(lo, hi, a, b):
    return lambda P, N: mix(rgb(lo), rgb(hi), (P[:, 1] - a) / (b - a))


def radial(lo, hi, a, b, c=(0, 0, 0), axes=(0, 1)):
    return lambda P, N: mix(rgb(lo), rgb(hi), (np.linalg.norm((P - c)[:, list(axes)], axis=1) - a) / (b - a))


GOLD = vert("FFB300", "FFEC55", -1.6, 2.2)
PINK = vert("E0128F", "FF6AE0", -1.5, 1.5)
CYAN = vert("0AA8FF", "7CFFF4", -1.5, 1.5)
VIOLET = vert("6A1FE0", "C06BFF", -1.5, 1.5)


def gem(at, r, paint, deep=0.8):
    """Pietra sfaccettata: ottagono bombato, spigoli netti, luce dentro."""
    return Part(ball(r, at, 6, 4, (1, 1, deep)), paint, line=0.03, gloss=1.0, crease=20, glow=0.35)


def flatx(loop, depth, paint, at=(0, 0, 0), r=None, bevel=0.05, **kw):
    return Part(move(extrude([loop], depth, bevel), at, r), paint, **kw)


def spin2(deg):
    a = deg * D
    return np.array(((math.cos(a), -math.sin(a)), (math.sin(a), math.cos(a))))


def hand(length, w):
    """Lancetta di orologio: gambo, occhiello a rombo e punta."""
    return np.array(
        [(-w, -length * 0.22), (w, -length * 0.22), (w * 0.6, length * 0.55), (w * 2.4, length * 0.7), (w * 0.9, length * 0.76),
         (0, length), (-w * 0.9, length * 0.76), (-w * 2.4, length * 0.7), (-w * 0.6, length * 0.55)]
    )


def gearx(r, tooth, n, thick, paint, at=(0, 0, 0), hole=0.22, spokes=0, bevel=0.05, **kw):
    """Ingranaggio in piedi (piano XY)."""
    a = np.arange(n * 4) * 2 * math.pi / (n * 4) + math.pi / (n * 4)
    rr = np.where((np.arange(n * 4) % 4) < 2, r + tooth, r)
    outer = np.stack((rr * np.cos(a), rr * np.sin(a)), 1)
    out = [Part(move(extrude([outer, ngon(n, r - hole)], thick, bevel), at), paint, **kw)]
    for k in range(spokes):
        bar = np.array([(-0.06, 0), (0.06, 0), (0.06, r - hole * 0.6), (-0.06, r - hole * 0.6)]) @ spin2(k * 360 / spokes).T
        out.append(flatx(bar, thick * 0.6, paint, at, line=0, bevel=0))
    return out


# ---------- aureola: corona-orologio in piedi, perno al centro ----------
def halo():
    R = 1.25
    ring = [Part(move(torus(R, 0.17, 32, 6, 1.0), r=rot("x", 90)), GOLD, gloss=0.95)]
    ring.append(Part(move(torus(R - 0.25, 0.045, 24, 4), r=rot("x", 90)), flat("FFF3B0"), line=0.02, glow=0.7))
    for k in range(12):
        a = k * 30 * D
        big = k % 3 == 0  # una pietra che passa l'anello: si vede davanti e dietro
        ring.append(gem((R * math.sin(a), R * math.cos(a), 0), 0.2 if big else 0.15, PINK if k % 2 else CYAN, 1.5 if big else 1.8))
    for deg, L in ((0, 0.95), (-32, 0.65), (32, 0.65), (-60, 0.45), (60, 0.45)):  # punte di corona
        loop = np.array([(-0.2, 0), (0.2, 0), (0.09, L * 0.45), (0.16, L * 0.66), (0, L), (-0.16, L * 0.66), (-0.09, L * 0.45)])
        d = spin2(-deg)
        ring.append(flatx(loop @ d.T + d @ (0, R + 0.1), 0.14, GOLD))
        ring.append(gem((*(d @ (0, R + 0.1 + L * 0.66)), 0), 0.11, CYAN if deg else PINK, 1.1))
    ring2 = [Part(move(torus(1.72, 0.065, 32, 4), r=rot("x", 90)), VIOLET, line=0.03, glow=0.4)]
    for k in range(16):
        d = spin2(k * 22.5)
        big = k % 4 == 0
        loop = ngon(4, 0.24 if big else 0.1) if big else np.array([(-0.03, -0.1), (0.03, -0.1), (0.03, 0.1), (-0.03, 0.1)])
        ring2.append(flatx(loop @ d.T + d @ (0, 1.72), 0.09, PINK if big else CYAN, line=0.02 if big else 0, glow=0.5))
    big_hand = [flatx(hand(1.08, 0.065), 0.07, GOLD, (0, 0, 0.03), line=0.035), gem((0, 0.78, 0.08), 0.09, CYAN)]
    small_hand = [flatx(hand(0.75, 0.085), 0.07, PINK, (0, 0, -0.05), line=0.035, glow=0.3)]
    core = []
    for s in (1, -1):
        core.append(Part(lathe([(0, s * 0.02), (0.07, s * 0.05), (0.2, s * 0.2), (0.17, s * 0.3), (0, s * 0.31)], 10), CYAN, line=0.03, gloss=1, glow=0.5))
        core.append(Part(lathe([(0, s * 0.3), (0.25, s * 0.31), (0.25, s * 0.38), (0, s * 0.4)], 10), GOLD, line=0.03))
    return {"ownerfx_halo": ring, "ownerfx_ring": ring2, "ownerfx_hand_a": big_hand, "ownerfx_hand_b": small_hand, "ownerfx_core": core}


# ---------- ali: perno alla radice, sulla schiena ----------
BONE = np.array([(0.05, 0.0), (0.85, 0.95), (1.95, 1.75), (3.15, 2.2), (4.05, 2.95)])
STOPS = ("34F0FF", "3D8BFF", "8A3CFF", "E334E8", "FF3D9A", "FF7A4D", "FFC22E")


def along(t):
    i = min(int(t), len(BONE) - 2)
    return BONE[i] + (BONE[i + 1] - BONE[i]) * (t - i)


def blade(at, deg, L, w, color, z):
    d = spin2(deg)
    loop = np.array([(0, -0.1), (L * 0.22, -w / 2), (L * 0.68, -w * 0.34), (L, 0), (L * 0.6, w * 0.34), (L * 0.2, w / 2), (0, 0.1)])
    base = rgb(color)

    def paint(P, N):
        q = (P[:, :2] - at) @ d
        col = mix(mix(base, V(1, 1, 1), 0.05), mix(base, V(1, 1, 1), 0.72), soft(L * 0.55, q[:, 0], L * 0.45))
        col = mix(col, mix(base, V(0.2, 0.0, 0.45), 0.45), soft(0.0, q[:, 1], 0.03) * 0.55)  # due facce del cristallo
        return mix(col, V(1, 1, 1), soft(0.035, np.abs(q[:, 1]), 0.015))

    return flatx(loop @ d.T + at, 0.13, paint, (0, 0, z), bevel=0.065, line=0.05, gloss=0.8, glow=0.6, crease=30)


def wing():
    path = [(*p, 0) for p in BONE]
    frame = [Part(tube(path, (0.27, 0.22, 0.18, 0.13, 0.09), 6), GOLD, gloss=0.95)]
    frame.append(flatx(hand(1.1, 0.075) @ spin2(-42).T + BONE[-1], 0.12, GOLD))
    for i, t in enumerate((0.55, 1.25, 1.95, 2.65, 3.35)):  # lancette corte a copertura delle radici
        deg = -96 + i * 19
        frame.append(flatx(hand(1.0, 0.075) @ spin2(deg - 90).T + along(t), 0.4 + 0.02 * i, GOLD if i % 2 else PINK, line=0.035, bevel=0.08))
        frame.append(gem((*along(t), 0), 0.15, CYAN, 2.2))
    frame += gearx(0.34, 0.11, 8, 0.14, VIOLET, (*along(3.0), 0), 0.14, bevel=0)
    gear = gearx(0.56, 0.15, 8, 0.62, GOLD, (0, 0, 0), 0.2, 3, gloss=0.95)
    gear += gearx(0.27, 0.09, 8, 0.78, CYAN, (0, 0, 0), 0.13, glow=0.3, bevel=0)
    gear.append(gem((0, 0, 0), 0.22, PINK, 2.3))
    lo, hi = [], []
    ts = (0.3, 0.8, 1.35, 1.95, 2.55, 3.15, 3.85)
    degs = (-101, -87, -72, -57, -42, -25, -6)
    lengths = (1.9, 2.5, 3.0, 3.4, 3.6, 3.3, 2.7)
    for i, (t, deg, L) in enumerate(zip(ts, degs, lengths)):
        (lo if i < 3 else hi).append(blade(along(t), deg, L, 0.5 + 0.1 * min(i, 4), STOPS[i], 0.035 * (i % 2)))
    return {"gear": gear, "bone": frame, "low": lo, "high": hi}


def wings():
    """Un'ala sola: la sinistra e' la stessa mesh girata di mezzo giro attorno a Y, quindi e' uguale davanti e dietro."""
    out = {f"ownerfx_{k}": v for k, v in wing().items()}
    for part in (p for v in out.values() for p in v):
        part.both = True
    return out


# ---------- quadrante a terra: perno al centro, steso ----------
def lay(loop, thick, paint, y=0.0, **kw):
    return Part(move(extrude([loop], thick, 0, False), (0, y, 0), rot("x", -90)), paint, **kw)


def annulus(R, r, thick, paint, n=48, **kw):
    return Part(move(extrude([ngon(n, R), ngon(n, r)], thick, 0, False), r=rot("x", -90)), paint, **kw)


def floor():
    def runes(P, N):
        x, z = P[:, 0], P[:, 2]
        r, a = np.hypot(x, z), np.arctan2(x, z)
        col = mix(rgb("4B16C8"), rgb("B23CFF"), (r - 4.4) / 1.0)
        k = np.floor(a / (2 * math.pi) * 36)
        u = (a / (2 * math.pi) * 36 - k - 0.5) * r * 2 * math.pi / 36
        v = r - 4.93
        sq = np.maximum(np.abs(u), np.abs(v))
        shape = np.where(k % 3 == 0, np.abs(np.abs(u) + np.abs(v) - 0.24), np.where(k % 3 == 1, np.abs(sq - 0.19), np.minimum(np.abs(u), np.abs(v - u * 1.4)) + (sq > 0.26)))
        col = mix(col, rgb("8FFFF6"), soft(0.05, shape, 0.02))
        return mix(col, rgb("FFE35A"), soft(0.09, np.minimum(r - 4.45, 5.4 - r), 0.02))

    outer = [annulus(5.45, 4.42, 0.06, runes, 40, line=0, gloss=0.2, glow=0.85, uv=0.55)]
    for k in range(12):
        d = spin2(k * 30)
        big = k % 3 == 0
        loop = np.array([(0, -0.5), (0.26, 0), (0, 0.85 if big else 0.45), (-0.26, 0)])
        outer.append(lay(loop @ d.T + d @ (0, 5.55), 0.12, GOLD if big else flat("FF4FD8"), 0.04, line=0.05, glow=0.6, uv=0.5))

    def ticks(P, N):
        r, a = np.hypot(P[:, 0], P[:, 2]), np.arctan2(P[:, 0], P[:, 2])
        col = np.tile(rgb("FFC21F"), (len(P), 1))
        t = np.abs(np.angle(np.exp(24j * a))) / 24 * r
        col = mix(col, rgb("7A1AB8"), soft(0.05, t, 0.015) * (r > 2.75) * (r < 3.1))
        return mix(col, rgb("FFF6C0"), soft(0.045, np.abs(r - 3.2), 0.015))

    inner = [annulus(3.35, 2.6, 0.08, ticks, 28, line=0.045, glow=0.75, uv=0.55)]
    inner.append(annulus(1.55, 1.3, 0.07, flat("46F2FF"), 16, line=0.04, glow=0.8, uv=0.4))
    for k in range(8):
        d = spin2(k * 45)
        inner.append(lay(np.array([(-0.09, 1.6), (0.09, 1.6), (0, 2.45)]) @ d.T, 0.06, flat("46F2FF"), line=0.035, glow=0.8, uv=0.4))
    gears = []
    for k in range(4):
        x, y = spin2(k * 90 + 45) @ (0, 3.9)
        size = 0.6 if k % 2 else 0.42
        a = np.arange(8 * 4) * 2 * math.pi / 32
        rr = np.where((np.arange(32) % 4) < 2, size + 0.14, size)
        loops = [np.stack((x + rr * np.cos(a), y + rr * np.sin(a)), 1), ngon(8, size * 0.45, c=(x, y))]
        gears.append(Part(move(extrude(loops, 0.09, 0, False), r=rot("x", -90)), flat("FFB11F") if k % 2 else flat("36D9FF"), line=0.045, glow=0.65, uv=0.45))
    hands = [lay(hand(4.2, 0.12), 0.08, flat("FFE760"), 0.09, line=0.05, glow=0.7, uv=0.5),
             lay(hand(2.9, 0.16) @ spin2(-105).T, 0.08, flat("FF54C8"), 0.11, line=0.05, glow=0.7, uv=0.5)]
    wave = [Part(torus(1.0, 0.03, 32, 3, 0.6), flat("FFF6C8"), line=0, gloss=0, glow=1, uv=0.2)]
    return {"ownerfx_dial_out": outer, "ownerfx_dial_in": inner, "ownerfx_dial_gears": gears, "ownerfx_dial_hands": hands, "ownerfx_wave": wave}


def step():
    """Impronta: piccolo quadrante."""
    parts = [annulus(0.62, 0.46, 0.05, flat("FFD83A"), 14, line=0.04, glow=0.8, uv=0.5)]
    for k in range(4):
        d = spin2(k * 90)
        parts.append(lay(np.array([(-0.06, 0.66), (0.06, 0.66), (0, 0.95)]) @ d.T, 0.05, flat("46F2FF"), line=0.03, glow=0.8, uv=0.5))
    parts.append(lay(hand(0.42, 0.04), 0.05, flat("FF54C8"), 0.02, line=0.025, glow=0.8, uv=0.5))
    parts.append(lay(hand(0.3, 0.05) @ spin2(-100).T, 0.05, flat("FF54C8"), 0.03, line=0.025, glow=0.8, uv=0.5))
    return {"ownerfx_step": parts}


# ---------- orbita: schegge di epoche ----------
def orbit():
    crystal = [Part(lathe([(0, -0.62), (0.28, -0.08), (0.2, 0.2), (0, 0.62)], 6), CYAN, gloss=1, crease=20, glow=0.45),
               Part(move(lathe([(0, -0.3), (0.13, 0), (0, 0.3)], 6), (0.27, -0.2, 0.05), rot("z", -30)), PINK, gloss=1, crease=20, glow=0.45)]
    cog = gearx(0.36, 0.13, 8, 0.16, vert("FF9500", "FFE050", -0.5, 0.5), hole=0.19, spokes=4, bevel=0, gloss=0.95)
    cog.append(gem((0, 0, 0.06), 0.11, PINK, 1.2))
    glass = []
    for s in (1, -1):
        glass.append(Part(lathe([(0, s * 0.02), (0.08, s * 0.06), (0.25, s * 0.26), (0.22, s * 0.4), (0, s * 0.41)], 10), PINK, line=0.035, gloss=1, glow=0.4))
        glass.append(Part(lathe([(0, s * 0.4), (0.33, s * 0.41), (0.33, s * 0.51), (0, s * 0.53)], 10), GOLD, line=0.035))
    coin = [Part(move(lathe([(0, -0.08), (0.42, -0.08), (0.48, 0), (0.42, 0.08), (0, 0.08)], 16), r=rot("x", 90)), GOLD, gloss=0.95)]
    for z in (0.1, -0.1):
        coin.append(flatx(ngon(5, 0.27, 0.12), 0.06, flat("FF3D9A"), (0, 0, z * 1.3), line=0, bevel=0.02))
    return {"ownerfx_crystal": crystal, "ownerfx_cog": cog, "ownerfx_glass": glass, "ownerfx_coin": coin}


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    meshes, png = bake({**halo(), **wings(), **floor(), **step(), **orbit()}, 1024)
    save("owner", meshes, png)
