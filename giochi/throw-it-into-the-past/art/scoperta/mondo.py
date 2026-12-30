"""I sei mondi della scoperta (w1..w6) e il palco `pod`: out/world_{r}.glb, out/pod.glb, out/foglio_mondi.jpg.

Coordinate Roblox (X destra, Y su, +Z verso la camera). Colore, ombre e riflesso sono cotti in una texture
1024 per GLB; il contorno e' un guscio rovesciato. Uso: python mondo.py [1..6|pod ...] [foglio] (senza nomi: tutto).
"""
import math, random, sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector, geometry

OUT = Path(__file__).parent / "out"
TAU = math.tau
INK = "1C0C38"

def V(*a): return Vector(a)
def rgb(h): return Vector(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
def mix(a, b, t): t = max(0.0, min(1.0, t)); return a * (1 - t) + b * t
def ramp(lo, hi, y0, y1):
    lo, hi = rgb(lo), rgb(hi)
    return lambda p: mix(lo, hi, (p.y - y0) / (y1 - y0))

# ---------------------------------------------------------------- forme

class Mesh:
    """Un pezzo: vertici, facce, colore per vertice, quanto prende luce, contorno."""
    def __init__(self, name, line):
        self.name, self.line, self.V, self.F, self.C, self.lit, self.smooth, self.ink = name, line, [], [], [], [], [], []

    def add(self, verts, faces, col, smooth=True, lit=True, line=None):
        if isinstance(col, str):
            c = rgb(col); col = lambda p: c
        base = len(self.V)
        verts = [Vector(v) for v in verts]
        # normali verso fuori: volume con segno
        vol = 0.0
        for f in faces:
            for i in range(1, len(f) - 1):
                vol += verts[f[0]].dot(verts[f[i]].cross(verts[f[i + 1]]))
        if vol < 0:
            faces = [tuple(reversed(f)) for f in faces]
        self.V += verts
        self.C += [col(v) for v in verts]
        self.lit += [float(lit)] * len(verts)
        for f in faces:
            self.F.append(tuple(base + i for i in f)); self.smooth.append(smooth); self.ink.append(False)
        w = self.line if line is None else line
        if w:
            normals = [Vector() for _ in verts]
            for f in faces:
                n = geometry.normal([verts[i] for i in f])
                for i in f:
                    normals[i] += n
            base2 = len(self.V)
            self.V += [v + n.normalized() * w for v, n in zip(verts, normals)]
            self.C += [rgb(INK)] * len(verts)
            self.lit += [0.0] * len(verts)
            for f in faces:
                self.F.append(tuple(base2 + i for i in reversed(f))); self.smooth.append(False); self.ink.append(True)

    def tris(self):
        return sum(len(f) - 2 for f in self.F)

def turn(rx=0, ry=0, rz=0):
    m = Matrix.Rotation(math.radians(ry), 3, "Y") @ Matrix.Rotation(math.radians(rx), 3, "X")
    return m @ Matrix.Rotation(math.radians(rz), 3, "Z")

def place(vs, at, rot):
    m = turn(*rot); at = V(*at)
    return [m @ v + at for v in vs]

def grid(rows, n, closed_ends=True):
    """Facce fra anelli di n vertici."""
    fs = []
    for j in range(rows - 1):
        for i in range(n):
            k = (i + 1) % n
            fs.append((j * n + i, j * n + k, (j + 1) * n + k, (j + 1) * n + i))
    if closed_ends:
        fs += [tuple(reversed(range(n))), tuple(range((rows - 1) * n, rows * n))]
    return fs

def blob(m, at, size, col, e=1.0, seg=12, rings=7, rot=(0, 0, 0), **kw):
    """Superellissoide: e=1 palla, e piccolo = scatola bombata. size = semiassi."""
    sp = lambda v: math.copysign(abs(v) ** e, v)
    vs = []
    for j in range(1, rings):
        b = -math.pi / 2 + math.pi * j / rings
        for i in range(seg):
            a = TAU * (i + 0.5) / seg
            vs.append(V(size[0] * sp(math.cos(b)) * sp(math.cos(a)), size[1] * sp(math.sin(b)), size[2] * sp(math.cos(b)) * sp(math.sin(a))))
    fs = grid(rings - 1, seg, False)
    n = len(vs); vs += [V(0, -size[1], 0), V(0, size[1], 0)]
    for i in range(seg):
        k = (i + 1) % seg
        fs += [(n, k, i), (n + 1, (rings - 2) * seg + i, (rings - 2) * seg + k)]
    m.add(place(vs, at, rot), fs, col, **kw)

def lathe(m, at, profile, col, seg=12, rot=(0, 0, 0), caps=True, **kw):
    """Profilo [(raggio, y)] dal basso in alto, attorno a Y."""
    vs = [V(r * math.cos(TAU * (i + 0.5) / seg), y, r * math.sin(TAU * (i + 0.5) / seg)) for r, y in profile for i in range(seg)]
    kw.setdefault("smooth", False)
    m.add(place(vs, at, rot), grid(len(profile), seg, caps), col, **kw)

def tube(m, path, radii, col, sides=6, **kw):
    pts = [V(*p) for p in path]
    if not isinstance(radii, (list, tuple)):
        radii = [radii] * len(pts)
    elif len(radii) == 2:
        radii = [radii[0] + (radii[1] - radii[0]) * i / (len(pts) - 1) for i in range(len(pts))]
    vs, ref = [], None
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if ref is None:
            ref = d.orthogonal().normalized()
        ref = (ref - d * ref.dot(d)).normalized()
        o = d.cross(ref)
        vs += [p + (ref * math.cos(TAU * k / sides) + o * math.sin(TAU * k / sides)) * radii[i] for k in range(sides)]
    m.add(vs, grid(len(pts), sides), col, **kw)

def arc(cx, cy, z, r, a0, a1, n):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n)), z) for i in range(n + 1)]

def prism(m, at, poly, depth, col, bevel=0.12, rot=(0, 0, 0), back=False, **kw):
    """Sagoma nel piano XY estrusa verso +Z, con smusso davanti. back=True: faccia dietro anche lei smussata."""
    n = len(poly)
    c = Vector((sum(p[0] for p in poly) / n, sum(p[1] for p in poly) / n))
    def ring(z, inset):
        out = []
        for p in poly:
            d = Vector(p) - c
            k = max(0.0, 1 - inset / max(d.length, 1e-6))
            out.append(V(c.x + d.x * k, c.y + d.y * k, z))
        return out
    layers = [(-depth / 2, bevel), (-depth / 2 + bevel, 0)] if back else [(-depth / 2, 0)]
    layers += [(depth / 2 - bevel, 0), (depth / 2, bevel)]
    vs = [v for z, i in layers for v in ring(z, i)]
    fs = grid(len(layers), n, False)
    last = (len(layers) - 1) * n
    for t in geometry.tessellate_polygon([vs[:n]]):
        fs.append(tuple(reversed(t)))
    for t in geometry.tessellate_polygon([vs[last:]]):
        fs.append(tuple(last + i for i in t))
    # i triangoli dei tappi vanno orientati come i fianchi
    def flip(f, sign):
        nz = geometry.normal([vs[i] for i in f]).z
        return f if nz * sign > 0 else tuple(reversed(f))
    fs = [flip(f, -1) if all(i < n for i in f) else flip(f, 1) if all(i >= last for i in f) else f for f in fs]
    kw.setdefault("smooth", False)
    m.add(place(vs, at, rot), fs, col, **kw)

def ngon(n, r, a=90.0, inner=None):
    k = n * (2 if inner else 1)
    return [((inner if inner and i % 2 else r) * math.cos(math.radians(a) + TAU * i / k),
             (inner if inner and i % 2 else r) * math.sin(math.radians(a) + TAU * i / k)) for i in range(k)]

def gear(m, at, r, teeth, depth, col, hub, rot=(0, 0, 0), spokes=True, seg=None, **kw):
    pts = []
    for i in range(teeth):
        for f, k in ((0.0, 0.84), (0.18, 1.0), (0.5, 1.0), (0.68, 0.84)):
            a = TAU * (i + f) / teeth
            pts.append((r * k * math.cos(a), r * k * math.sin(a)))
    prism(m, at, pts, depth, col, bevel=min(0.18, r * 0.06), rot=rot, **kw)
    mat = turn(*rot); at = V(*at)
    front = lambda z: at + mat @ V(0, 0, z)
    if spokes:  # canale scuro + mozzo
        prism(m, front(depth / 2 + 0.02), ngon(seg or 12, r * 0.62), 0.08, hub, bevel=0.02, rot=rot, line=0)
        for k in range(3):
            prism(m, front(depth / 2 + 0.1), [(-r * 0.62, -r * 0.08), (r * 0.62, -r * 0.08), (r * 0.62, r * 0.08), (-r * 0.62, r * 0.08)],
                  0.14, col, bevel=0.04, rot=(rot[0], rot[1], rot[2] + 60 * k), line=0, **kw)
    blob(m, front(depth / 2 + 0.12), (r * 0.2, r * 0.2, r * 0.12), col, seg=8, rings=4, rot=rot, **kw)

def crystal(m, base, tip, r, light, dark, sides=6, **kw):
    a, b = V(*base), V(*tip)
    d = (b - a); L = d.length; d /= L
    x = d.orthogonal().normalized(); y = d.cross(x)
    ring = lambda t, k: [a + d * L * t + (x * math.cos(TAU * i / sides) + y * math.sin(TAU * i / sides)) * r * k for i in range(sides)]
    vs = ring(0, 0.8) + ring(0.72, 1.0) + [b]
    fs = grid(2, sides, False) + [tuple(reversed(range(sides)))]
    fs += [(sides + i, sides + (i + 1) % sides, 2 * sides) for i in range(sides)]
    lo, hi = rgb(dark), rgb(light)
    # ogni faccia ha il suo tono: le facce si leggono anche da lontano
    for n, f in enumerate(fs):
        tone = (0.0, 0.45, 0.15, 0.7, 0.05, 0.3)[n % 6]
        pts = [vs[i] for i in f]
        col = lambda p, tone=tone: mix(mix(lo, hi, (p - a).dot(d) / L), rgb("FFFFFF"), tone * 0.45)
        m.add(pts, [tuple(range(len(pts)))], col, smooth=False, line=0, **{"lit": 0.5, **kw})
    if m.line and kw.get("line", None) is None:  # un solo guscio per tutto il cristallo
        shell(m, vs, fs, m.line)

def shell(m, vs, fs, w):
    vs = [Vector(v) for v in vs]
    normals = [Vector() for _ in vs]
    vol = sum(vs[f[0]].dot(vs[f[i]].cross(vs[f[i + 1]])) for f in fs for i in range(1, len(f) - 1))
    if vol < 0:
        fs = [tuple(reversed(f)) for f in fs]
    for f in fs:
        n = geometry.normal([vs[i] for i in f])
        for i in f:
            normals[i] += n
    base = len(m.V)
    m.V += [v + n.normalized() * w for v, n in zip(vs, normals)]
    m.C += [rgb(INK)] * len(vs); m.lit += [0.0] * len(vs)
    for f in fs:
        m.F.append(tuple(base + i for i in reversed(f))); m.smooth.append(False); m.ink.append(True)

def star(m, at, r, col, points=5, depth=None, rot=(0, 0, 0), **kw):
    prism(m, at, ngon(points, r, 90, r * 0.48), depth or r * 0.4, col, bevel=r * 0.12, rot=rot, **kw)

def gem(m, at, r, col, **kw):
    blob(m, at, (r, r * 1.25, r * 0.7), col, e=1.5, seg=6, rings=4, smooth=False, **kw)

def puff(m, at, r, col, seg=10, rings=5, **kw):
    blob(m, at, (r, r * 0.75, r * 0.85), col, seg=seg, rings=rings, **kw)

# ---------------------------------------------------------------- mondo 1: bottega dell'orologiaio

BRASS = lambda y0, y1: ramp("D97F12", "FFD24A", y0, y1)
COPPER = lambda y0, y1: ramp("B84A28", "FF9A55", y0, y1)
WOOD = lambda y0, y1: ramp("6A2E1C", "B85C2E", y0, y1)
CREAM = "FFF0C2"

def clock_face(m, at, r, rim, seg=20, rot=(0, 0, 0), numbers=True):
    mat = turn(*rot); at = V(*at)
    p = lambda x, y, z: at + mat @ V(x, y, z)
    prism(m, p(0, 0, 0), ngon(seg, r), 0.5, rim, bevel=0.18, rot=rot)
    prism(m, p(0, 0, 0.28), ngon(seg, r * 0.8), 0.12, CREAM, bevel=0.04, rot=rot, line=0)
    if numbers:
        for i in range(12):
            a = TAU * i / 12
            big = i % 3 == 0
            prism(m, p(r * 0.64 * math.cos(a), r * 0.64 * math.sin(a), 0.36), ngon(4, r * (0.09 if big else 0.05), math.degrees(a)), 0.08, "5A2A48", bevel=0.01, rot=rot, line=0)
    for ang, ln, w in ((60, 0.62, 0.06), (150, 0.44, 0.085)):
        a = math.radians(ang); d = V(math.cos(a), math.sin(a), 0); n = V(-d.y, d.x, 0)
        pts = [-d * r * 0.1 - n * r * w, d * r * ln, -d * r * 0.1 + n * r * w]
        prism(m, p(0, 0, 0.44 + w), [(q.x, q.y) for q in pts], 0.1, "3A1650", bevel=0.02, rot=rot, line=0)
    blob(m, p(0, 0, 0.55), (r * 0.09,) * 3, "E8336A", seg=8, rings=4, line=0)

def w1(P):
    a, b, c, d, h = P
    # a: ingranaggio grande su piedistallo
    lathe(a, (0, 0, 0), [(1.9, 0), (1.9, 0.7), (1.3, 1.0), (0.7, 1.4), (0.55, 3.2)], WOOD(0, 3), seg=10)
    gear(a, (0, 4.8, 0), 2.7, 10, 0.9, BRASS(2, 7.5), "7A3A18")
    gear(a, (1.9, 1.9, 0.9), 1.1, 8, 0.5, COPPER(1, 3), "6A2A20", spokes=False)
    # b: pendola
    blob(b, (0, 0.6, 0), (1.9, 0.7, 1.3), WOOD(0, 1.2), e=0.35, seg=12, rings=6)
    blob(b, (0, 3.6, 0), (1.35, 2.7, 0.9), WOOD(1, 6), e=0.3, seg=12, rings=6)
    prism(b, (0, 3.5, 0.92), [(-0.8, -1.9), (0.8, -1.9), (0.8, 1.2), (0, 1.9), (-0.8, 1.2)], 0.14, "3B1730", bevel=0.05, line=0)
    tube(b, [(0, 5.0, 1.05), (0.25, 2.6, 1.1)], 0.07, BRASS(2, 5), sides=4, line=0)
    blob(b, (0.28, 2.4, 1.15), (0.55, 0.55, 0.2), BRASS(1.8, 3), seg=10, rings=5, line=0)
    blob(b, (0, 7.5, 0), (1.85, 1.6, 1.0), WOOD(6, 9), e=0.45, seg=12, rings=6)
    clock_face(b, (0, 7.55, 0.95), 1.35, BRASS(6, 9), seg=14, numbers=False)
    lathe(b, (0, 8.95, 0), [(0.9, 0), (0.35, 0.5), (0.45, 0.85), (0.02, 1.5)], BRASS(9, 10.4), seg=8)
    # c: mucchio basso
    gear(c, (-0.9, 1.7, 0), 1.9, 9, 0.8, COPPER(0, 3.5), "6A2A20")
    gear(c, (1.35, 1.1, 0.5), 1.25, 8, 0.6, BRASS(0, 2.4), "7A3A18", spokes=False)
    blob(c, (0.2, 0.35, 0.3), (2.6, 0.45, 1.3), WOOD(0, 1), e=0.4, seg=12, rings=5)
    # d: lampione a lanterna
    lathe(d, (0, 0, 0), [(1.0, 0), (1.0, 0.45), (0.35, 0.9), (0.28, 5.4), (0.6, 5.7)], WOOD(0, 6), seg=8)
    blob(d, (0, 6.7, 0), (1.05, 1.15, 1.05), ramp("FFA51E", "FFF3A6", 5.6, 7.8), e=0.7, seg=10, rings=6, lit=False)
    for x in (-0.95, 0.95):
        tube(d, [(x * 0.6, 5.6, 0), (x * 1.12, 6.7, 0), (x * 0.6, 7.8, 0)], 0.12, BRASS(5.5, 8), sides=5, line=0.05)
    lathe(d, (0, 7.75, 0), [(1.25, 0), (0.75, 0.55), (0.2, 0.85), (0.32, 1.15), (0.02, 1.4)], BRASS(7.7, 9.2), seg=10)
    # hero: parete della bottega con arco scuro e ingranaggi giganti
    blob(h, (0, 0.8, -0.6), (15.5, 1.3, 2.2), WOOD(0, 2), e=0.3, seg=18, rings=5)
    prism(h, (0, 0, -1.6), [(-9, 1), (9, 1), (9, 11)] + [(9 * math.cos(math.radians(a)), 11 + 7 * math.sin(math.radians(a))) for a in range(20, 161, 20)] + [(-9, 11)], 0.8, ramp("4A2038", "8A4634", 0, 18), bevel=0.3)
    tube(h, [(-9.2, 1, -0.9), (-9.2, 11, -0.9)] + arc(0, 11, -0.9, 9.2, 160, 20, 7) + [(9.2, 11, -0.9), (9.2, 1, -0.9)], 0.55, WOOD(1, 19), sides=6)
    gear(h, (-11.5, 8, 0), 5.2, 14, 1.3, BRASS(2, 14), "7A3A18")
    gear(h, (-8.6, 16.3, -0.8), 3.4, 11, 1.0, COPPER(12, 20), "6A2A20")
    gear(h, (-14.6, 14.6, -1.2), 2.4, 9, 0.8, BRASS(12, 18), "7A3A18", spokes=False)
    gear(h, (11.8, 6.6, 0), 4.4, 12, 1.3, COPPER(2, 12), "6A2A20")
    gear(h, (14, 13.2, -0.9), 3.0, 10, 1.0, BRASS(10, 17), "7A3A18")
    clock_face(h, (7.2, 17.6, 0), 4.2, BRASS(13, 22), seg=18)
    gear(h, (1.2, 19.4, -1.4), 2.6, 9, 0.8, COPPER(17, 22), "6A2A20", spokes=False)
    for x in (-15.6, 15.6):
        lathe(h, (x, 0, 0.6), [(1.2, 0), (0.75, 1.4), (0.75, 8), (1.1, 8.8), (0.02, 10.6)], WOOD(0, 10), seg=6)
        blob(h, (x, 11.2, 0.6), (0.8, 0.9, 0.8), ramp("FFA51E", "FFF3A6", 10.4, 12), e=0.7, seg=8, rings=5, lit=False)

# ---------------------------------------------------------------- mondo 2: ambra e preistoria

AMBER = lambda y0, y1: ramp("FF6A00", "FFD83A", y0, y1)
LEAF = lambda y0, y1: ramp("057A72", "2FE0B0", y0, y1)

def drop(m, at, r, h, seg=10, col=None, **kw):
    col = col or AMBER(at[1], at[1] + h)
    kw.setdefault("lit", 0.6)
    lathe(m, at, [(r * 0.45, 0), (r * 0.92, h * 0.12), (r, h * 0.28), (r * 0.8, h * 0.5), (r * 0.38, h * 0.74), (0.04, h)], col, seg=seg, smooth=True, **kw)
    blob(m, (at[0] - r * 0.38, at[1] + h * 0.36, at[2] + r * 0.9), (r * 0.16, r * 0.3, r * 0.1), "FFF6C8", seg=6, rings=4, lit=False, line=0)

def cell(m, at, r, depth, filled=True, **kw):
    x, y, z = at
    prism(m, at, ngon(6, r), depth, ramp("E08400", "FFD23E", y - r, y + r), bevel=r * 0.14, **kw)
    prism(m, (x, y, z + depth / 2 + 0.03), ngon(6, r * 0.66), 0.08, ramp("FF9400", "FFEC70", y - r, y + r) if filled else ramp("7A2E10", "B85A10", y - r, y + r), bevel=0.02, line=0, lit=not filled)

def frond(m, base, tip, bend, width, col, n=8):
    a, b, c = V(*base), V(*tip), V(*bend)
    pt = lambda t: a * (1 - t) ** 2 + c * 2 * t * (1 - t) + b * t * t
    tube(m, [pt(i / 6) for i in range(7)], [width * 0.14, 0.04], col, sides=4, line=0.05)
    for i in range(1, n):
        t = i / n
        p, q = pt(t), pt(t + 0.02)
        d = (q - p).normalized(); side = d.cross(V(0, 0, 1)).normalized()
        w = width * (1 - t * 0.7) * min(1, t * 4)
        for s in (-1, 1):
            u = (side * s + d * 0.75).normalized(); e = V(-u.y, u.x, 0).normalized()
            pts = [p, p + u * w * 0.5 - e * w * 0.42, p + u * w, p + u * w * 0.5 + e * w * 0.42]
            prism(m, (0, 0, p.z), [(k.x, k.y) for k in pts], 0.16, col, bevel=0.04, line=0.05)

def w2(P):
    a, b, c, d, h = P
    # a: favo
    for x, y, f in ((-1.2, 1.5, True), (1.2, 1.5, False), (0, 3.6, True), (-2.4, 3.6, False), (-1.2, 5.7, True)):
        cell(a, (x, y, 0), 1.38, 1.2, f)
    drop(a, (0.9, 4.1, 0.2), 0.7, 1.9, seg=8)
    blob(a, (-0.2, 0.3, 0), (3.0, 0.55, 1.4), LEAF(0, 1), e=0.5, seg=12, rings=5)
    # b: felce
    for tip, bend, w in (((-3.4, 4.8, 0.4), (-1.2, 7.0, 0), 1.1), ((3.3, 5.4, 0.2), (1.0, 8.2, 0), 1.1), ((0.5, 9.4, -0.3), (-0.6, 5.6, 0), 1.2)):
        frond(b, (0, 0.3, 0), tip, bend, w * 1.6, ramp("067A74", "4CF0A8", 0, 9), n=5)
    drop(b, (0, 0, 0.3), 1.1, 2.1, seg=8)
    # c: gocce basse
    drop(c, (-1.2, 0, 0), 1.45, 3.9)
    drop(c, (1.3, 0, 0.6), 1.15, 2.7)
    drop(c, (0.25, 0, 1.5), 0.6, 1.3, seg=8)
    for x, ang in ((-2.6, 40), (2.7, -40)):
        prism(c, (x, 0.9, -0.2), [(-0.45, -1.1), (0, -1.5), (0.55, -0.4), (0.35, 0.9), (0, 1.6), (-0.6, 0.2)], 0.3, LEAF(0, 2.5), rot=(0, 0, ang))
    # d: colonna di resina con foglia imprigionata
    lathe(d, (0, 0, 0), [(1.5, 0), (0.8, 0.8), (0.55, 3.6), (0.75, 4.8)], ramp("5A2A14", "B06018", 0, 5), seg=8)
    drop(d, (0, 4.6, 0), 2.1, 5.6, seg=12)
    prism(d, (0.1, 6.6, 2.02), [(0, -1.3), (0.75, -0.3), (0.5, 0.7), (0, 1.4), (-0.5, 0.7), (-0.75, -0.3)], 0.2, LEAF(5.3, 8), rot=(0, 0, -25), line=0.06)
    # hero: alveare-arco, felci giganti, gocce che pendono
    prism(h, (0, 0, -2.2), [(-9.5, 0), (9.5, 0), (10, 9)] + [(10 * math.cos(math.radians(a)), 9 + 8.5 * math.sin(math.radians(a))) for a in range(20, 161, 20)] + [(-10, 9)], 0.8, ramp("063C4C", "0E6A68", 0, 18), bevel=0.3)
    R = 2.0; row = R * 1.5; col = R * math.sqrt(3)
    random.seed(2)
    cells = [(-3, 0), (-3, 1), (-3, 2), (-3, 3), (-2.5, 4), (-2, 5), (-1, 5.6), (0, 6), (1, 5.6), (2, 5), (2.5, 4), (3, 3), (3, 2), (3, 1), (3, 0), (-4, 1), (4, 1), (-4, 2), (4, 2)]
    for i, (cx, cy) in enumerate(cells):
        x, y = cx * col + (0 if int(cy) % 2 == 0 else 0), 2.0 + cy * row
        cell(h, (x, y, random.uniform(-0.9, 0.2)), R * 1.06, 1.4, i % 3 != 1)
    for x, y, r, s in ((-5.4, 14.6, 0.9, 3.0), (-1.8, 17.2, 0.65, 2.0), (4.2, 15.6, 1.0, 3.4), (-9.4, 11.8, 0.7, 2.2), (9.6, 11.4, 0.6, 1.8)):
        lathe(h, (x, y, 0.4), [(0.04, -s), (r * 0.75, -s * 0.86), (r, -s * 0.68), (r * 0.4, -s * 0.35), (r * 0.22, 0)], AMBER(y - s, y), seg=8, smooth=True)
    for side in (-1, 1):
        for tip, bend, w in (((side * 16.8, 15.5, 1), (side * 10.5, 16, 0), 1.9), ((side * 17, 6.5, 1.6), (side * 14, 11, 1), 1.7)):
            frond(h, (side * 13, 0.5, 1.2), tip, bend, w * 1.5, ramp("056A72", "2FE8A8", 0, 16), n=6)
        drop(h, (side * 11.5, 0, 2), 2.0, 5.4, seg=10)
    blob(h, (0, 0.3, 0), (16, 1.0, 2.6), ramp("04505A", "12A088", -0.5, 1.3), e=0.45, seg=18, rings=5)

# ---------------------------------------------------------------- mondo 3: grotta di cristalli

CYAN, PINK, VIO = ("B8FFFF", "00A0F0"), ("FFC0F0", "F018B0"), ("E0C0FF", "7028F0")
ROCK = lambda y0, y1: ramp("24145A", "6A48B8", y0, y1)

def cluster(m, base, items, sides=6):
    for dx, dy, dz, ang, L, r, pal in items:
        a = math.radians(ang)
        p = V(base[0] + dx, base[1] + dy, base[2] + dz)
        crystal(m, p, p + V(-math.sin(a) * L, math.cos(a) * L, dz * 0.25), r, *pal, sides=sides)

def rock(m, at, size, col, seg=9, rings=5, seed=1):
    random.seed(seed)
    blob(m, at, size, col, e=0.7, seg=seg, rings=rings, smooth=False, rot=(0, random.uniform(0, 40), 0))

def w3(P):
    a, b, c, d, h = P
    cluster(a, (0, 0.4, 0), [(0, 0, 0, 3, 6.0, 1.05, CYAN), (-1.2, 0, 0.4, 30, 3.8, 0.75, CYAN), (1.3, 0, 0.3, -34, 4.2, 0.8, VIO), (0.4, 0, 1.1, -12, 2.2, 0.55, PINK)])
    rock(a, (0, 0.4, 0.2), (2.7, 0.75, 1.8), ROCK(-0.3, 1.2), seed=3)
    cluster(b, (0, 0.5, 0), [(0, 0, 0, -5, 9.6, 1.15, PINK), (-1.2, 0, 0.3, 22, 6.0, 0.85, VIO), (1.2, 0, 0.3, -28, 4.8, 0.8, PINK), (-0.3, 0, 1.2, 10, 2.6, 0.6, CYAN), (1.6, 0, -0.5, -48, 3.0, 0.5, VIO)])
    rock(b, (0, 0.5, 0.2), (2.8, 0.9, 2.0), ROCK(-0.3, 1.5), seed=4)
    cluster(c, (0, 0.4, 0), [(-0.9, 0, 0, 24, 3.3, 0.8, VIO), (0.5, 0, 0.3, -8, 4.0, 0.85, CYAN), (1.6, 0, 0.2, -40, 2.5, 0.6, PINK), (-0.1, 0, 1.0, 40, 1.6, 0.45, PINK), (-2.0, 0, 0.2, 55, 1.8, 0.45, CYAN)])
    rock(c, (0, 0.35, 0.2), (3.0, 0.65, 1.8), ROCK(-0.3, 1), seed=5)
    rock(d, (0, 1.5, -0.2), (1.9, 1.9, 1.6), ROCK(0, 3.4), seed=6)
    cluster(d, (0, 3.0, 0), [(0, 0, 0, 0, 5.4, 1.2, VIO), (-1.1, -0.4, 0.3, 42, 3.4, 0.7, CYAN), (1.1, -0.4, 0.3, -46, 3.0, 0.7, CYAN), (0.2, -0.3, 1.1, -15, 1.9, 0.5, PINK)])
    # hero: arco di roccia scura, cristalli giganti ai lati, stalattiti
    prism(h, (0, 0, -3.0), [(-12, 0), (12, 0), (13, 11)] + [(13 * math.cos(math.radians(a)), 11 + 8 * math.sin(math.radians(a))) for a in range(20, 161, 20)] + [(-13, 11)], 0.6, ramp("130A36", "351C70", 0, 19), bevel=0.3)
    random.seed(9)
    for i, ang in enumerate(range(-5, 186, 19)):
        a = math.radians(ang)
        rock(h, (12 * math.cos(a), 8.5 + 11.5 * math.sin(a), -1.6), (3.0, 2.7, 1.8), ROCK(2, 24), seg=8, seed=20 + i)
    for side in (-1, 1):
        p, q = (CYAN, PINK) if side < 0 else (PINK, CYAN)
        cluster(h, (side * 10.8, 0.8, 0.5), [(0, 0, 0, side * -8, 15.5, 2.0, p), (side * 2.6, 0, 0.6, side * -30, 9.0, 1.4, VIO), (side * -2.8, 0, 0.9, side * 16, 7.0, 1.15, q), (side * 0.3, 0, 2.2, side * -16, 3.8, 0.9, q), (side * 1.6, 9.5, -0.8, side * -62, 5.0, 0.85, p), (side * 1.2, 14.5, -0.8, side * -38, 4.0, 0.7, q),
            (side * -0.6, 16.8, -0.8, side * 25, 3.2, 0.6, VIO), (side * 4.8, 0, 1.8, side * -48, 4.2, 0.8, p)], sides=6)
        rock(h, (side * 11, 0.7, 0.6), (4.4, 1.6, 2.8), ROCK(-0.5, 2.5), seed=40)
    for x, y, L, r, pal in ((-7.5, 19, 5.0, 1.0, VIO), (-4.8, 19.8, 2.8, 0.65, CYAN), (6.4, 19.6, 4.4, 0.95, CYAN), (9.4, 17.8, 3.0, 0.7, PINK), (1.6, 20.6, 2.4, 0.6, PINK)):
        crystal(h, (x, y + 0.5, 0), (x, y - L, 0.4), r, pal[1], pal[0], sides=5)
    rock(h, (0, 0.2, -1.5), (8.0, 1.2, 1.8), ROCK(-0.5, 1.5), seg=12, seed=50)

# ---------------------------------------------------------------- mondo 4: cosmo

def planet(m, at, r, lo, hi, band, ring=None, seg=14, rings=9):
    x, y, z = at
    l, h_, b = rgb(lo), rgb(hi), rgb(band)
    def col(p):
        t = (p.y - y) / r
        c = mix(l, h_, t * 0.5 + 0.5)
        return mix(c, b, 0.85) if int((t + 1.0 + 0.12 * math.sin((p.x - x) * 2.2 / r * 2)) * 3.4) % 2 == 0 else c
    blob(m, at, (r, r, r), col, seg=seg, rings=rings)
    if ring:
        mat = turn(14, 0, -18); o = V(*at)
        n = 24
        loop = lambda k, yy: [mat @ V(math.cos(TAU * i / n) * k, yy, math.sin(TAU * i / n) * k) + o for i in range(n)]
        vs = loop(r * 1.35, 0.07 * r) + loop(r * 1.95, 0) + loop(r * 1.35, -0.07 * r)
        fs = [(j * n + i, j * n + (i + 1) % n, ((j + 1) % 3) * n + (i + 1) % n, ((j + 1) % 3) * n + i) for j in range(3) for i in range(n)]
        m.add(vs, fs, ring, smooth=False)

def moon(m, at, r, depth, col, tilt=0, n=10):
    outer = [(r * math.cos(math.radians(a)), r * math.sin(math.radians(a))) for a in [60 + 240 * i / n for i in range(n + 1)]]
    end, start = outer[-1], outer[0]
    cx, cr = start[0] + r * 0.0, start[1]
    inner = [(start[0] - r * 0.62 * math.sin(math.pi * i / n), end[1] + (start[1] - end[1]) * i / n) for i in range(1, n)]
    prism(m, at, outer + inner, depth, col, bevel=depth * 0.28, rot=(0, 0, tilt), back=False)

def nube(m, at, k, col, seg=9, rings=5):
    x, y, z = at
    for dx, dy, dz, r in ((0, 0, 0, 1.35), (-1.45, -0.25, 0.2, 0.95), (1.45, -0.2, 0.1, 1.0), (0.55, 0.45, -0.3, 0.9)):
        puff(m, (x + dx * k, y + dy * k, z + dz * k), r * k, col, seg=seg, rings=rings)

def w4(P):
    a, b, c, d, h = P
    nube(a, (0, 0.9, 0), 1.0, ramp("4B1FB0", "B27BFF", 0, 2), seg=8)
    tube(a, [(0, 1.2, 0), (0.6, 2.6, 0), (0, 4.2, 0)], [0.3, 0.12], "8FD8FF", sides=5, lit=False, line=0.06)
    planet(a, (0, 5.8, 0), 2.0, "E0391E", "FFC247", "FF7A2A", ring=ramp("5FE8FF", "C9FBFF", 4.5, 7), seg=12, rings=8)
    nube(b, (0, 0.9, 0), 1.15, ramp("2A2AA8", "7A8CFF", 0, 2.2), seg=8)
    moon(b, (0, 5.9, 0), 3.4, 1.4, ramp("FFB52E", "FFF6A8", 2.5, 9), tilt=-18, n=12)
    star(b, (1.5, 7.0, 0.3), 0.8, "7FF4FF", lit=False)
    nube(c, (-0.8, 1.0, 0), 1.25, ramp("5A18A8", "FF74D8", 0, 2.4))
    nube(c, (1.6, 0.6, 0.9), 0.7, ramp("2430B0", "4FC8FF", 0, 1.4), seg=8)
    star(c, (1.3, 3.0, 0), 0.9, "FFE14A", rot=(0, 0, -15), lit=False)
    star(c, (-2.0, 3.6, -0.2), 0.55, "7FF4FF", rot=(0, 0, 20), lit=False)
    nube(d, (0, 0.8, 0), 0.9, ramp("4B1FB0", "B27BFF", 0, 1.8), seg=8)
    tube(d, [(0, 1, 0), (-0.8, 3.4, 0), (0.6, 6.0, 0), (0, 8.6, 0)], 0.1, "9FB4FF", sides=4, lit=False, line=0.05)
    for x, y, r, col, t in ((-0.7, 3.2, 0.95, "FF6AD0", 12), (0.65, 5.9, 1.2, "7FF4FF", -10), (0, 8.8, 1.6, "FFD83A", 0)):
        star(d, (x, y, 0.1), r, col, rot=(0, 0, t), lit=False)
    # hero: nebulosa calma al centro, archi di stelle, grandi pianeti ai lati
    prism(h, (0, 9, -3.6), ngon(24, 9.0), 0.4, ramp("2A1478", "5A2AC0", 0, 18), bevel=0.15, line=0.12)
    prism(h, (0, 9, -3.3), ngon(20, 6.0), 0.2, ramp("180A50", "30168A", 3, 15), bevel=0.05, line=0)
    for k in range(3):
        pts, wid = [], []
        for i in range(10):
            a_ = TAU * k / 3 + i * 0.36
            r = 2.0 + i * 1.02
            pts.append((r * math.cos(a_), 9 + r * math.sin(a_), -2.9))
            wid.append(0.12 + 0.75 * math.sin(math.pi * (i + 0.5) / 10.5))
        tube(h, pts, wid, ramp(*(("FF4AC8", "B45CFF") if k != 1 else ("3FD0FF", "7F8CFF")), 2, 16), sides=4, lit=False, line=0.1)
    for rad, z, col, wid in ((14.6, -1.0, "B45CFF", 0.34), (12.4, -1.6, "3F8BFF", 0.24)):
        tube(h, arc(0, 5.5, z, rad, 4, 176, 16), wid, col, sides=5, lit=False, line=0.1)
    for i, ang in enumerate(range(16, 170, 19)):
        a_ = math.radians(ang)
        star(h, (14.6 * math.cos(a_), 5.5 + 14.6 * math.sin(a_), -0.2), 1.25 if i % 2 == 0 else 0.8, "FFE14A" if i % 2 == 0 else "8FF6FF", rot=(0, 0, ang - 90), lit=False)
    planet(h, (-10.6, 10.2, 0), 4.0, "D01C8C", "FF9A4A", "FFD24A", ring=ramp("4FE0FF", "D0FBFF", 7, 13), seg=14, rings=9)
    planet(h, (12.6, 6.2, 0.6), 3.0, "1070D0", "6FF0E0", "2FB8F0", seg=14, rings=9)
    moon(h, (10.8, 16.4, 0), 3.2, 1.2, ramp("FFB52E", "FFF6A8", 13, 20), tilt=20, n=12)
    for x, y, r in ((-7, 19.5, 0.6), (3, 21.4, 0.8), (-2.6, 17.8, 0.4), (15.6, 12.6, 0.6), (-15.5, 17, 0.7)):
        star(h, (x, y, -1), r, "FFFFFF", points=4, lit=False, line=0.07)
    for side in (-1, 1):
        nube(h, (side * 10.6, 1.3, 0.4), 2.4, ramp("3A1496", "A866FF", -0.5, 4), seg=8, rings=4)
    nube(h, (0, 0.2, -1.2), 2.0, ramp("24126E", "5A30C0", -1, 2), seg=8, rings=4)

# ---------------------------------------------------------------- mondo 5: paradosso

MAG = lambda y0, y1: ramp("B0108A", "FF4FC8", y0, y1)
TEAL = lambda y0, y1: ramp("06808C", "2FF5E0", y0, y1)

def melted(m, at, r, rim, depth=0.45, n=18, sag=1.0, rot=(0, 0, 0)):
    """Orologio sciolto: cerchio che cola in basso."""
    def shape(k):
        pts = []
        for i in range(n):
            a = TAU * i / n
            x, y = math.cos(a) * r, math.sin(a) * r
            if y < 0:
                y *= 1 + sag * math.exp(-((math.cos(a) - 0.25) ** 2) * 9) + 0.15 * sag
            x += 0.12 * r * math.sin(y / r * 2.4)
            pts.append((x * k, y * k))
        return pts
    mat = turn(*rot); o = V(*at)
    prism(m, o, shape(1.0), depth, rim, bevel=depth * 0.3, rot=rot)
    prism(m, o + mat @ V(0, 0, depth / 2 + 0.03), shape(0.78), 0.08, ramp("F4D8FF", "FFFFFF", at[1] - r, at[1] + r), bevel=0.02, rot=rot, line=0)
    for i in range(0, 12, 1):
        a = TAU * i / 12
        prism(m, o + mat @ V(math.cos(a) * r * 0.6, math.sin(a) * r * 0.6, depth / 2 + 0.11), ngon(4, r * 0.06), 0.06, "4A106A", bevel=0.01, rot=rot, line=0)
    for pts in ([(-0.06, 0), (0.0, 0.58), (0.06, 0)], [(0, 0.06), (0.4, -0.34), (-0.05, -0.05)]):
        prism(m, o + mat @ V(0, 0, depth / 2 + 0.18), [(x * r, y * r) for x, y in pts], 0.08, "2A0A50", bevel=0.01, rot=rot, line=0)

def stairs(m, at, n, dx, dy, col_a, col_b, w=1.4):
    x, y, z = at
    top = []
    for i in range(n):
        top += [(x + i * dx, y + i * dy), (x + (i + 1) * dx, y + i * dy)]
    under = [(x + n * dx, y + (n - 1) * dy - abs(dy) * 1.3), (x + dx, y - abs(dy) * 1.3), (x, y - abs(dy) * 1.3)]
    prism(m, (0, 0, z), top + under, w * 1.3, col_a, bevel=0.1, line=0.1)
    for i in range(n):
        blob(m, (x + (i + 0.5) * dx, y + i * dy + 0.12, z), (abs(dx) * 0.58, 0.2, w * 0.82), col_b, e=0.2, seg=8, rings=3)

def mirror(m, at, w, h_, frame, glass, seg=14, shine=True):
    x, y, z = at
    pts = [(w * math.cos(TAU * i / seg), h_ * math.sin(TAU * i / seg)) for i in range(seg)]
    prism(m, at, pts, 0.6, frame, bevel=0.2)
    prism(m, (x, y, z + 0.34), [(p * 0.76, q * 0.82) for p, q in pts], 0.1, glass, bevel=0.03, line=0, lit=False)
    if not shine:
        return
    prism(m, (x - w * 0.2, y + h_ * 0.15, z + 0.45), [(-w * 0.3, -h_ * 0.25), (w * 0.05, h_ * 0.4), (w * 0.22, h_ * 0.4), (-w * 0.2, -h_ * 0.35)], 0.06, "E8FFFF", bevel=0.01, line=0, lit=False)

def w5(P):
    a, b, c, d, h = P
    blob(a, (0, 1.5, -0.3), (1.6, 1.5, 1.3), TEAL(0, 3), e=0.25, seg=10, rings=5, rot=(0, 15, 0))
    melted(a, (0, 4.6, 1.1), 2.3, MAG(1, 7), sag=1.1, n=16)
    stairs(b, (-2.4, 8.8, 0), 6, 0.95, -1.05, MAG(2, 9), TEAL(2, 9))
    tube(b, [(-2.8, 0, 0), (-3.0, 4.5, 0), (-2.4, 8.8, 0)], 0.28, "6A20C0", sides=5)
    melted(b, (1.6, 8.4, 0.2), 1.3, ramp("FF9A1E", "FFE14A", 6, 10), depth=0.35, n=14, sag=0.6, rot=(0, 0, 180))
    for x, y, z, s, rz, col in ((-1.3, 1.1, 0, 1.15, 12, MAG(0, 2.4)), (1.3, 0.85, 0.7, 0.85, -20, TEAL(0, 1.8)), (-0.6, 3.1, 0.2, 0.7, 40, TEAL(2.3, 4)), (2.2, 2.9, -0.3, 0.5, 25, MAG(2.3, 3.5))):
        blob(c, (x, y, z), (s, s, s), col, e=0.2, seg=10, rings=6, rot=(12, 25, rz))
    melted(c, (0.5, 2.1, 1.4), 0.9, ramp("FF9A1E", "FFE14A", 1, 3), depth=0.3, n=12, sag=0.8, rot=(0, 0, 25))
    lathe(d, (0, 0, 0), [(1.6, 0), (1.6, 0.6), (0.5, 1.2), (0.4, 2.4)], TEAL(0, 2.5), seg=8)
    mirror(d, (0, 6.3, 0), 2.3, 4.0, MAG(2.3, 10.3), ramp("35208A", "4FE8FF", 3, 9.5))
    star(d, (0, 10.9, 0.1), 0.9, "FFE14A", points=4, lit=False)
    # hero: portale-specchio scuro, orologi giganti sciolti, scale capovolte
    mirror(h, (0, 9, -3.0), 9.8, 10.5, ramp("52108A", "9A28C8", -1, 20), ramp("160A45", "3A1470", 0, 19), seg=24, shine=False)
    melted(h, (-12.4, 12.2, 0), 4.6, MAG(5, 17), depth=1.0, n=20, sag=1.0, rot=(0, 0, -12))
    melted(h, (12.8, 7.6, 0.5), 3.8, TEAL(2, 12), depth=0.9, n=18, sag=0.9, rot=(0, 0, 14))
    melted(h, (9.6, 17.2, -0.5), 2.6, ramp("FF9A1E", "FFE14A", 14, 20), depth=0.7, n=16, sag=0.5, rot=(0, 0, 160))
    stairs(h, (-13, 22.4, -1), 8, 1.55, -0.95, MAG(15, 23), TEAL(15, 23), w=1.1)
    stairs(h, (16, 14.2, -1.2), 5, -1.1, 0.95, TEAL(13, 19), MAG(13, 19), w=1.0)
    for x, y, s, col in ((-15.5, 19.5, 0.9, TEAL(18, 21)), (3.8, 21.6, 0.8, MAG(20, 23)), (15.8, 20, 1.1, MAG(18, 22))):
        blob(h, (x, y, 0), (s, s, s), col, e=0.2, seg=8, rings=5, rot=(30, 40, 20))
    for side in (-1, 1):
        lathe(h, (side * 11.5, 0, 0.8), [(2.2, 0), (2.2, 0.8), (0.9, 1.8), (0.7, 5.0 + side), (1.6, 6.0 + side)], TEAL(0, 6) if side < 0 else MAG(0, 7), seg=8)
        for i in range(3):
            blob(h, (side * (15.2 - i * 0.3), 1.1 + i * 2.1, 1.2 - i * 0.2), (1.2 - i * 0.2,) * 3, MAG(0, 7) if (i + (side > 0)) % 2 else TEAL(0, 7), e=0.2, seg=8, rings=5, rot=(0, 30 + 20 * i, 14 * i * side))
    blob(h, (0, 0.2, -0.8), (16, 0.9, 2.4), ramp("2A0E60", "6A22A8", -0.6, 1.1), e=0.3, seg=18, rings=4)

# ---------------------------------------------------------------- mondo 6: tempio d'oro ed eclissi

GOLD = lambda y0, y1: ramp("E07A00", "FFDD55", y0, y1)
DEEP = lambda y0, y1: ramp("20105E", "4B2AA8", y0, y1)

def column(m, x, y, z, r, h_, seg=10, flame=True):
    blob(m, (x, y + 0.35, z), (r * 1.6, 0.4, r * 1.6), GOLD(y, y + 0.8), e=0.3, seg=min(seg, 8), rings=4)
    lathe(m, (x, y + 0.7, z), [(r * 1.12, 0), (r, 0.3), (r * 0.82, h_), (r * 1.05, h_ + 0.25)], ramp("D9A050", "FFF3C8", y, y + h_), seg=seg)
    for t in (0.14, 0.9):
        lathe(m, (x, y + 0.7 + h_ * t, z), [(r * 1.18, 0), (r * 1.18, 0.3)], GOLD(y, y + h_), seg=seg, line=0, caps=False)
    blob(m, (x, y + h_ + 1.25, z), (r * 1.55, 0.36, r * 1.55), GOLD(y + h_ + 0.7, y + h_ + 1.6), e=0.3, seg=min(seg, 8), rings=4)
    if flame:
        drop(m, (x, y + h_ + 1.6, z), r * 0.85, r * 2.6, seg=6, col=ramp("FF5A00", "FFF27A", y + h_ + 1.6, y + h_ + 1.6 + r * 2.6), lit=False)

def w6(P):
    a, b, c, d, h = P
    column(a, 0, 0, 0, 1.05, 7.0, seg=10)
    # b: obelisco
    blob(b, (0, 0.5, 0), (2.0, 0.6, 2.0), DEEP(0, 1.2), e=0.25, seg=8, rings=4)
    lathe(b, (0, 1.0, 0), [(1.5, 0), (1.35, 0.3), (0.85, 7.2)], GOLD(1, 8.5), seg=4)
    lathe(b, (0, 8.25, 0), [(1.0, 0), (0.02, 1.7)], "FFF6B0", seg=4, lit=False)
    for y, r in ((3.0, 0.42), (5.4, 0.34)):
        gem(b, (0, y, 1.0 - y * 0.045), r, "4FF0FF", lit=False, line=0.05)
    lathe(b, (0, 1.4, 0), [(1.55, 0), (1.55, 0.35)], DEEP(1, 2), seg=4)
    # c: braciere
    lathe(c, (0, 0, 0), [(1.7, 0), (1.7, 0.4), (0.5, 0.9), (0.45, 1.6), (1.9, 2.4), (2.05, 2.9)], GOLD(0, 3), seg=12)
    drop(c, (0, 2.8, 0), 1.25, 2.8, col=ramp("FF4A00", "FFD23E", 2.8, 5.6), lit=False)
    drop(c, (-0.95, 2.8, 0.4), 0.65, 1.7, seg=8, col=ramp("FF7A00", "FFF27A", 2.8, 4.5), lit=False)
    drop(c, (0.95, 2.8, 0.4), 0.6, 1.5, seg=8, col=ramp("FF7A00", "FFF27A", 2.8, 4.3), lit=False)
    for x in (-1.2, 0, 1.2):
        gem(c, (x, 2.45, 1.85 if x == 0 else 1.45), 0.28, "4FF0FF", lit=False, line=0.05)
    # d: clessidra sacra
    blob(d, (0, 0.5, 0), (2.1, 0.6, 2.1), DEEP(0, 1.2), e=0.25, seg=8, rings=4)
    for y in (1.3, 7.4):
        lathe(d, (0, y, 0), [(1.8, 0), (2.0, 0.3), (1.8, 0.65)], GOLD(y, y + 0.7), seg=10)
    lathe(d, (0, 1.95, 0), [(1.35, 0), (1.5, 0.9), (0.3, 2.65), (1.5, 4.4), (1.35, 5.45)], ramp("FFB000", "8FF6FF", 3.2, 6.2), seg=10, smooth=True, lit=False)
    for x in (-1.75, 1.75):
        tube(d, [(x, 1.6, 0), (x, 7.6, 0)], 0.22, GOLD(1.5, 7.6), sides=6)
    star(d, (0, 9.2, 0), 1.3, "FFE14A", points=8, lit=False)
    # hero: eclissi con corona, tempio a ali, scalinata
    E = (0.0, 16.4, -2.6)
    R = 5.0
    for n, r0, r1, wid, z, col, off in ((12, 5.0, 8.6, 6.5, -0.55, ramp("FF8A00", "FFD23E", 8, 25), 0), (12, 5.0, 7.0, 6.0, -0.35, ramp("FFD23E", "FFF9C0", 10, 23), 15)):
        for i in range(n):
            a_ = math.radians(90 + off + 360 * i / n)
            k = 0.8 if math.sin(a_) < -0.3 else 1.0
            p = lambda rr, da: (rr * math.cos(a_ + math.radians(da)), rr * math.sin(a_ + math.radians(da)))
            prism(h, (E[0], E[1], E[2] + z), [p(r0, -wid), p(r1 * (k if r1 > 8 else 1), 0), p(r0, wid)], 0.4, col, bevel=0.1, line=0.12, lit=False)
    def disk(rad, z, col, depth=0.5, n=19, **kw):
        prism(h, (E[0], E[1], E[2] + z), ngon(n, rad), depth, col, bevel=0.15, **kw)
    disk(R + 1.0, 0, ramp("FFB000", "FFF27A", 11, 22), lit=False)
    disk(R + 0.35, 0.35, "FFFBE0", depth=0.3, lit=False, line=0)
    disk(R, 0.6, ramp("08041C", "1C0E48", 12, 21), depth=0.3, lit=False, line=0)
    # ali di lancette d'oro: un ventaglio di lame a punta di picche per lato
    for side in (-1, 1):
        for i, (ang, L) in enumerate(((36, 11.8), (21, 12.4), (6, 11.4), (-9, 9.6), (-24, 7.4))):
            a_ = math.radians(ang)
            d_ = V(side * math.cos(a_), math.sin(a_), 0); n_ = V(-d_.y, d_.x, 0)
            o = V(side * 4.6, E[1] + 0.8 - i * 0.7, 0)
            pts = [o + d_ * L * f + n_ * w for f, w in ((0, -0.5), (0.7, -0.9), (0.76, -1.45), (1.0, 0), (0.76, 1.45), (0.7, 0.9), (0, 0.5))]
            prism(h, (0, 0, -3.3 - i * 0.2), [(q.x, q.y) for q in pts], 0.35,
                  GOLD(9, 24) if i % 2 == 0 else ramp("FFC22E", "FFF6B0", 9, 24), bevel=0.1, line=0.16, lit=0.6)
    # alone di gemme dietro la corona
    for i in range(12):
        a_ = TAU * (i + 0.5) / 12
        if math.sin(a_) > -0.2:
            gem(h, (E[0] + 9.3 * math.cos(a_), E[1] + 8.4 * math.sin(a_), -1.0), 0.55, "4FF0FF" if i % 2 else "FF6AD0", lit=False, line=0.1)
    # ali del tempio: colonne a gradini che scendono verso il centro
    for side in (-1, 1):
        blob(h, (side * 12.2, 1.0, 0), (4.9, 1.0, 2.2), DEEP(0, 2), e=0.25, seg=10, rings=4)
        for x, hh in ((8.6, 5.0), (11.9, 6.8), (15.3, 8.6)):
            column(h, side * x, 1.7, 0.3, 0.9, hh, seg=6)
        gem(h, (side * 12.2, 1.1, 2.3), 0.6, "4FF0FF", lit=False)
    # porta calma dietro il pet: indaco con cornice d'oro sottile
    prism(h, (0, 0, -3.4), [(-7, 0), (7, 0), (7, 7)] + [(7 * math.cos(math.radians(a)), 7 + 4.5 * math.sin(math.radians(a))) for a in range(30, 151, 30)] + [(-7, 7)], 0.6, DEEP(-6, 14), bevel=0.25)
    tube(h, [(-7.1, 0, -2.9), (-7.1, 7, -2.9)] + arc(0, 7, -2.9, 1, 150, 30, 4)[0:0] + [(7.1 * math.cos(math.radians(a)), 7 + 4.6 * math.sin(math.radians(a)), -2.9) for a in range(180, -1, -30)] + [(7.1, 0, -2.9)], 0.3, ramp("B06A10", "E0A830", 0, 12), sides=5)
    for i, (w_, y) in enumerate(((11.0, -0.0), (9.4, 0.8), (7.8, 1.5))):
        blob(h, (0, y + 0.35, 1.2 - i * 1.2), (w_, 0.45, 1.3), ramp("7A4A30", "C89040", 0, 2.2), e=0.2, seg=12, rings=4)

# ---------------------------------------------------------------- palco

def pod_mesh(m):
    """Raggio 11, faccia a y=0. Il rilievo resta sotto 0.14 perche' il pet ci sta sopra."""
    lathe(m, (0, 0, 0), [(9.2, -2.3), (10.0, -1.9), (9.6, -1.3), (10.4, -1.0), (10.5, -0.35), (10.1, -0.12)], ramp("241060", "5A2CC0", -2.3, 0), seg=30)
    def flat(r0, r1, y, col, seg=30, line=0.0):
        lathe(m, (0, 0, 0), [(r1, y - 0.14), (r1 - 0.06, y), (r0 + 0.06, y), (r0, y - 0.14)], col, seg=seg, line=line, caps=False)
    lathe(m, (0, 0, 0), [(10.15, -0.3), (10.0, -0.1)], "3A1C90", seg=30, line=0, caps=False)
    lathe(m, (0, 0, 0), [(3.0, -0.12), (3.0, -0.02), (2.9, 0.0)], "F7DCA0", seg=30, line=0)
    flat(3.0, 3.35, 0.06, "F0A020")
    flat(3.35, 6.6, -0.02, "F0C880")
    flat(6.6, 7.0, 0.07, "F0A020")
    flat(7.0, 8.9, -0.02, "4A24A8")
    flat(8.9, 9.6, 0.1, "FFC22E")
    flat(9.6, 10.2, -0.04, "2E146E")
    for i in range(12):
        a = TAU * i / 12
        big = i % 3 == 0
        x, z = math.sin(a), math.cos(a)
        blob(m, (x * 5.55, 0.01, z * 5.55), (0.24 if big else 0.17, 0.09, 0.85 if big else 0.5), "5A2A78", e=0.4, seg=8, rings=3, rot=(0, math.degrees(a), 0), line=0)
    for i in range(24):
        a = TAU * (i + 0.5) / 24
        if i % 2:
            blob(m, (math.sin(a) * 7.95, 0.0, math.cos(a) * 7.95), (0.13, 0.08, 0.13), "FFD45A", seg=6, rings=2, line=0)
    # stella centrale bassa
    prism(m, (0, -0.02, 0), ngon(8, 2.5, 90, 1.0), 0.1, "FFB52E", bevel=0.04, rot=(-90, 0, 0), line=0)
    # ingranaggio di bordo
    for i in range(20):
        a = TAU * i / 20
        blob(m, (math.sin(a) * 10.55, -0.68, math.cos(a) * 10.55), (0.72, 0.42, 0.62), ramp("D97F12", "FFD24A", -1.1, -0.2), e=0.3, seg=8, rings=3, rot=(0, math.degrees(a), 0))
    cols = ("FFB52E", "FF8A1E", "3FF0FF", "A060FF", "FF3FC0", "FFE14A")
    for i in range(12):
        a = TAU * (i + 0.5) / 12
        x, z = math.sin(a), math.cos(a)
        blob(m, (x * 10.25, -1.5, z * 10.25), (0.7, 0.62, 0.3), ramp("E07A00", "FFDD55", -2.1, -0.9), e=0.8, seg=8, rings=3, rot=(0, math.degrees(a), 0), line=0)
        blob(m, (x * 10.55, -1.5, z * 10.55), (0.42, 0.52, 0.3), cols[i % 6], e=1.5, seg=6, rings=3, rot=(0, math.degrees(a), 0), smooth=False, lit=False, line=0.06)

# ---------------------------------------------------------------- texture, GLB

def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "CYCLES"; s.cycles.device = "CPU"
    s.render.threads_mode, s.render.threads = "FIXED", 3
    s.view_settings.view_transform = "Standard"

def to_object(m):
    me = bpy.data.meshes.new(m.name)
    me.from_pydata([(v.x, -v.z, v.y) for v in m.V], [], m.F)
    col = me.color_attributes.new("col", "FLOAT_COLOR", "POINT")
    for i, c in enumerate(m.C):
        col.data[i].color = (*[((k + 0.055) / 1.055) ** 2.4 if k > 0.04045 else k / 12.92 for k in c], 1)
    lit = me.attributes.new("lit", "FLOAT", "POINT")
    lit.data.foreach_set("value", m.lit)
    ink = me.attributes.new("ink", "BOOLEAN", "FACE")
    ink.data.foreach_set("value", m.ink)
    me.polygons.foreach_set("use_smooth", m.smooth)
    o = bpy.data.objects.new(m.name, me)
    bpy.context.scene.collection.objects.link(o)
    return o

def nodes(mat):
    mat.use_nodes = True
    t = mat.node_tree; t.nodes.clear()
    def N(kind, **props):
        n = t.nodes.new(kind)
        for k, v in props.items():
            setattr(n, k, v)
        return n
    def math_(op, a, b=None):
        n = N("ShaderNodeMath", operation=op)
        for i, v in enumerate((a, b)):
            if v is None: continue
            if isinstance(v, (int, float)): n.inputs[i].default_value = v
            else: t.links.new(v, n.inputs[i])
        return n.outputs[0]
    return t, N, math_

def bake_material(img, ao_dist):
    """Colore x (luce calda da alto-sinistra + ombra viola + occlusione) + riflesso lucido."""
    mat = bpy.data.materials.new("bake")
    t, N, M = nodes(mat)
    L = t.links.new
    col = N("ShaderNodeAttribute", attribute_name="col")
    lit = N("ShaderNodeAttribute", attribute_name="lit").outputs["Fac"]
    geo = N("ShaderNodeNewGeometry")
    def dot(vec):
        n = N("ShaderNodeVectorMath", operation="DOT_PRODUCT")
        L(geo.outputs["Normal"], n.inputs[0]); n.inputs[1].default_value = Vector(vec).normalized()
        return n.outputs["Value"]
    key = M("MAXIMUM", dot((-0.45, -0.6, 0.66)), 0.0)
    ao = N("ShaderNodeAmbientOcclusion", samples=16)
    ao.inputs["Distance"].default_value = ao_dist
    occ = M("ADD", 0.62, M("MULTIPLY", M("POWER", ao.outputs["AO"], 1.3), 0.38))
    def mixc(a, b, f, mode="MIX"):
        n = N("ShaderNodeMix", data_type="RGBA", blend_type=mode)
        if isinstance(f, float): n.inputs[0].default_value = f
        else: L(f, n.inputs[0])
        for sock, v in ((n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, tuple): sock.default_value = (*v, 1)
            else: L(v, sock)
        return n.outputs[2]
    light = mixc((0.48, 0.34, 0.8), (1.36, 1.27, 1.12), M("MINIMUM", M("ADD", M("MULTIPLY", key, 0.9), 0.38), 1.0))
    shaded = mixc(col.outputs["Color"], light, 1.0, "MULTIPLY")
    spec = M("MULTIPLY", M("POWER", M("MAXIMUM", dot((-0.3, -0.85, 0.45)), 0.0), 24.0), 0.35)
    shaded = mixc(shaded, (1.0, 1.0, 1.0), spec)
    shaded = mixc(shaded, (0.0, 0.0, 0.0), M("SUBTRACT", 1.0, occ))
    flat = mixc(col.outputs["Color"], (0.0, 0.0, 0.0), M("MULTIPLY", M("SUBTRACT", 1.0, ao.outputs["AO"]), 0.12))
    out = mixc(flat, shaded, lit)
    em = N("ShaderNodeEmission"); L(out, em.inputs[0])
    end = N("ShaderNodeOutputMaterial"); L(em.outputs[0], end.inputs[0])
    tex = N("ShaderNodeTexImage", image=img); t.nodes.active = tex
    return mat

def unwrap(objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
        o.data.uv_layers.new(name="UVMap")
        ink = [a.value for a in o.data.attributes["ink"].data]
        o.data.polygons.foreach_set("select", [not k for k in ink])
        o.data.vertices.foreach_set("select", [False] * len(o.data.vertices))
        o.data.edges.foreach_set("select", [False] * len(o.data.edges))
        for p in o.data.polygons:
            if not ink[p.index]:
                for i in p.vertices: o.data.vertices[i].select = True
                for i in p.loop_indices: o.data.edges[o.data.loops[i].edge_index].select = True
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004)
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(margin=0.004, rotate=True)
    bpy.ops.object.mode_set(mode="OBJECT")
    for o in objs:
        uv = o.data.uv_layers["UVMap"].data
        ink = [a.value for a in o.data.attributes["ink"].data]
        for p in o.data.polygons:
            for i in p.loop_indices:
                u = uv[i].uv
                uv[i].uv = (0.005, 0.005) if ink[p.index] else (0.015 + u.x * 0.983, 0.015 + u.y * 0.983)

def build(key):
    clear()
    if key == "pod":
        meshes = [Mesh("pod", 0.08)]
        pod_mesh(meshes[0]); name, ao = "pod", 0.7
    else:
        r = int(key)
        meshes = [Mesh(f"w{r}_{s}", 0.09) for s in "abcd"] + [Mesh(f"w{r}_hero", 0.15)]
        (w1, w2, w3, w4, w5, w6)[r - 1](meshes)
        name, ao = f"world_{r}", 1.4
        calm(meshes[4])
        wide = max(v.x for v in meshes[4].V) - min(v.x for v in meshes[4].V)
        for v in meshes[4].V:
            v.x *= min(1.0, 34.0 / wide)      # il contratto: hero largo al massimo 34
    for m in meshes:
        cap = 5000 if m.name == "pod" else 6000 if m.name.endswith("hero") else 1500
        size = [max(v[i] for v in m.V) - min(v[i] for v in m.V) for i in range(3)]
        print(f"MISURE {m.name}: {m.tris()} tri (max {cap}), {size[0]:.1f} x {size[1]:.1f} x {size[2]:.1f}")
        assert m.tris() <= cap, f"{m.name}: troppi triangoli ({m.tris()} > {cap})"
    objs = [to_object(m) for m in meshes]
    unwrap(objs)
    img = bpy.data.images.new(name, 1024, 1024, alpha=False)
    mat = bake_material(img, ao)
    for i, o in enumerate(objs):
        o.data.materials.append(mat)
        o.location.x = i * 200        # separati: l'occlusione di uno non sporca l'altro
    s = bpy.context.scene
    s.cycles.samples = 8
    ink_px = rgb(INK)
    for i, o in enumerate(objs):
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True)
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.bake(type="EMIT", use_clear=i == 0, margin=6)
    px = list(img.pixels)
    for y in range(11):
        for x in range(11):
            px[(y * 1024 + x) * 4:(y * 1024 + x) * 4 + 4] = (*ink_px, 1)
    img.pixels = px
    png = OUT / f"_{name}.png"
    img.filepath_raw = str(png); img.file_format = "PNG"; img.save()
    # GLB: un materiale, una texture, DoubleSided spento
    out = bpy.data.materials.new("atlante"); out.use_nodes = True; out.use_backface_culling = True
    tex = out.node_tree.nodes.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(str(png))
    out.node_tree.links.new(tex.outputs["Color"], out.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
    for o in objs:
        o.location.x = 0
        o.data.materials[0] = out
        for a in ("col", "lit", "ink"):
            o.data.attributes.remove(o.data.attributes[a])
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=str(OUT / f"{name}.glb"), use_selection=True, export_format="GLB")
    png.unlink()

def calm(m):
    """Dietro pet e numero l'hero e' piu' scuro e meno saturo."""
    for i, v in enumerate(m.V):
        fx = max(0.0, min(1.0, (10.0 - abs(v.x)) / 4.0))
        fy = max(0.0, min(1.0, (13.5 - v.y) / 3.0))
        k = fx * fy
        if k and m.lit[i] >= 0:
            c = m.C[i]
            grey = Vector((1, 1, 1)) * (c.x * 0.3 + c.y * 0.5 + c.z * 0.2)
            m.C[i] = mix(c, grey, 0.3 * k) * (1 - 0.3 * k)

# ---------------------------------------------------------------- foglio

SKY = {1: ("7A2E3C", "FFB24A"), 2: ("0A5A6A", "FF9A3A"), 3: ("1A0C55", "3A7AD0"), 4: ("07042A", "4A1C9A"), 5: ("2A0855", "0FA0B0"), 6: ("0C0636", "3A1C8A")}
FLOOR = {1: "4A1E22", 2: "06383C", 3: "170C40", 4: "0E0836", 5: "220A4A", 6: "180C48"}
# (pezzo, angolo da +Z, raggio, scala); specchiati a destra e sinistra
RING = (("c", 74, 13.0, 1.0), ("a", 96, 15.5, 1.0), ("d", 114, 17.5, 1.0), ("b", 135, 18.5, 1.0), ("c", 148, 13.5, 0.75), ("a", 84, 21.0, 1.1))
HERO_Z = -22.0
FLOOR_Y = -2.0

def unlit(image=None, color=None):
    mat = bpy.data.materials.new("foglio")
    t, N, M = nodes(mat)
    L = t.links.new
    em = N("ShaderNodeEmission")
    if image:
        tex = N("ShaderNodeTexImage", image=image); L(tex.outputs["Color"], em.inputs[0])
    else:
        em.inputs[0].default_value = (*[(k / 1.0) ** 2.2 for k in rgb(color)], 1)
    geo, tr, mx = N("ShaderNodeNewGeometry"), N("ShaderNodeBsdfTransparent"), N("ShaderNodeMixShader")
    L(geo.outputs["Backfacing"], mx.inputs[0]); L(em.outputs[0], mx.inputs[1]); L(tr.outputs[0], mx.inputs[2])
    end = N("ShaderNodeOutputMaterial"); L(mx.outputs[0], end.inputs[0])
    return mat

def load(name):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(OUT / f"{name}.glb"))
    new = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
    img = next(n.image for n in new[0].data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE")
    mat = unlit(img)
    for o in new:
        o.data.materials.clear(); o.data.materials.append(mat)
    return {o.name.split(".")[0]: o for o in new}

def shot(r, path, w, h):
    clear()
    s = bpy.context.scene
    world, pod = load(f"world_{r}"), load("pod")
    def put(src, x, y, z, yaw, k):
        o = src.copy(); s.collection.objects.link(o)
        o.location = (x, -z, y); o.rotation_mode = "XYZ"; o.rotation_euler = (0, 0, yaw); o.scale = (k, k, k)
    for o in world.values():
        o.hide_render = True
    def show(n, *a):
        put(world[f"w{r}_{n}"], *a)
        s.collection.objects[-1].hide_render = False
    for piece, ang, rad, k in RING:
        for side in (-1, 1):
            a = math.radians(ang) * side
            x, z = rad * math.sin(a), rad * math.cos(a)
            o = world[f"w{r}_{piece}"].copy(); s.collection.objects.link(o)
            o.hide_render = False
            o.location = (x, -z, FLOOR_Y); o.rotation_mode = "XYZ"
            o.rotation_euler = (0, 0, math.atan2(-x, 23 - z)); o.scale = (k, k, k)
    hero = world[f"w{r}_hero"]; hero.hide_render = False; hero.location = (0, -HERO_Z, FLOOR_Y)
    def prim(verts, faces, mat):
        me = bpy.data.meshes.new("x"); me.from_pydata(verts, [], faces); me.materials.append(mat)
        o = bpy.data.objects.new("x", me); s.collection.objects.link(o); return o
    n = 48
    prim([(80 * math.cos(TAU * i / n), 80 * math.sin(TAU * i / n), FLOOR_Y - 0.4) for i in range(n)], [tuple(range(n))], unlit(color=FLOOR[r]))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=20, radius=3, location=(0, 0, 3))
    bpy.context.object.data.materials.append(unlit(color="9A9AA4"))
    wd = bpy.data.worlds.new("w"); s.world = wd; wd.use_nodes = True
    t = wd.node_tree
    bg = t.nodes["Background"]
    tc, sep, mr, cr = [t.nodes.new(k) for k in ("ShaderNodeTexCoord", "ShaderNodeSeparateXYZ", "ShaderNodeMapRange", "ShaderNodeValToRGB")]
    t.links.new(tc.outputs["Generated"], sep.inputs[0]); t.links.new(sep.outputs["Z"], mr.inputs[0])
    mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = -0.05, 0.4
    t.links.new(mr.outputs[0], cr.inputs[0]); t.links.new(cr.outputs[0], bg.inputs[0])
    lin = lambda h_: (*[k ** 2.2 for k in rgb(h_)], 1)
    cr.color_ramp.elements[0].color = lin(SKY[r][1]); cr.color_ramp.elements[1].color = lin(SKY[r][0])
    cam = bpy.data.cameras.new("c"); cam.sensor_fit = "VERTICAL"; cam.angle = math.radians(42)
    co = bpy.data.objects.new("c", cam); s.collection.objects.link(co); s.camera = co
    co.location = (0, -23, 6)
    co.rotation_euler = (Vector((0, 0, 5.0)) - co.location).to_track_quat("-Z", "Y").to_euler()
    s.cycles.samples = 6; s.cycles.transparent_max_bounces = 48
    s.render.resolution_x, s.render.resolution_y, s.render.filepath = w, h, str(path)
    bpy.ops.render.render(write_still=True)

def sheet(which=range(1, 7), w=800, h=450):
    for r in which:
        shot(r, OUT / f"_foglio{r}.png", w, h)
    clear()
    paths = [OUT / f"_foglio{r}.png" for r in range(1, 7)]
    if not all(p.exists() for p in paths):
        return
    import numpy as np
    page = np.zeros((h * 3, w * 2, 4), np.float32)
    for i, p in enumerate(paths):
        img = bpy.data.images.load(str(p))
        a = np.empty(w * h * 4, np.float32); img.pixels.foreach_get(a)
        row = 2 - i // 2
        page[row * h:(row + 1) * h, (i % 2) * w:(i % 2 + 1) * w] = a.reshape(h, w, 4)
    out = bpy.data.images.new("foglio", w * 2, h * 3, alpha=True)
    out.pixels.foreach_set(page.ravel())
    out.filepath_raw = str(OUT / "foglio_mondi.jpg"); out.file_format = "JPEG"; out.save()
    for p in paths:
        p.unlink()

if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    args = sys.argv[1:]
    names = [a for a in args if a != "foglio"] or ([] if args else ["pod", "1", "2", "3", "4", "5", "6"])
    for k in names:
        build(k)
    if "foglio" in args or not args:
        sheet()
