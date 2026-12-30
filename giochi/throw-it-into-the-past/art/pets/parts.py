"""Pezzi pronti: ognuno restituisce Blob (o liste di Blob) da mettere in un pezzo del pet.

Coordinate del modello (= Meshes.luau): Y su, +Z avanti, base a 0. `d` = -1 lato sinistro (S), +1 destro (D).
"""

import bpy
import numpy as np
from mathutils import Vector
from mathutils.geometry import tessellate_polygon

from lib import INK, Blob, Patch, S, V, chain, curve, ell, frame, link, mix, normals, plate, ray, rgb, soft

WHITE, IVORY, PINK = rgb("FFFFFF"), rgb("FFF6E0"), rgb("FF5C9E")
GOLD, GOLD_D = rgb("FFC31F"), rgb("F07A0C")


# ---------- mesh esatte (punte nette, simmetriche: niente marching e decimazione) ----------
class _Mesh(Blob):

    def mesh(self):
        self.V, self.F, self.vn = self.build()
        self.ob = link("x", self.V, self.F)
        return self.ob


class Slab(_Mesh):
    """Lastra col contorno `outline` [(destra, su), ...] e il bordo smussato: ali, pinne, frecce."""

    exact = True  # gia' leggera: la versione lontana non la decima

    def __init__(self, origin, A, outline, thick, paint, line=0.034, uv=1.0, shade=True):
        self.o, self.A, self.P, self.t = V(*origin), A, np.asarray(outline, float), thick
        super().__init__(plate(self.o, A, self.P, thick, 0.03), paint, 0, line=line, uv=uv, shade=shade)

    def build(self):
        P = self.P
        x, y = P[:, 0], P[:, 1]
        if np.dot(x, np.roll(y, -1)) < np.dot(y, np.roll(x, -1)):  # in senso antiorario
            P = P[::-1]
        out = lambda e: np.stack((e[:, 1], -e[:, 0]), 1) / np.linalg.norm(e, axis=1)[:, None]
        a, b = out(P - np.roll(P, 1, 0)), out(np.roll(P, -1, 0) - P)
        miter = (a + b) / np.maximum(1 + (a * b).sum(1), 0.25)[:, None]
        miter *= np.minimum(1, 2.0 / np.maximum(np.linalg.norm(miter, axis=1), 1e-9))[:, None]
        Q = P - miter * min(0.045, self.t * 0.45)
        n = len(P)
        cap = [list(t) for t in tessellate_polygon([[Vector((*q, 0)) for q in Q]])]
        cap = [t if np.linalg.det(np.stack((Q[t[1]] - Q[t[0]], Q[t[2]] - Q[t[0]]))) > 0 else t[::-1] for t in cap]
        world = lambda p2, w: self.o + p2 @ self.A[:2] + w * self.A[2]
        # anelli: 0 orlo, 1 e 2 smusso davanti e dietro, 3 e 4 le facce (vertici doppi: facce piatte, bordo morbido)
        verts = np.concatenate([world(P, 0), world(Q, self.t / 2), world(Q, -self.t / 2), world(Q, self.t / 2), world(Q, -self.t / 2)])
        tri = []
        for i in range(n):
            j = (i + 1) % n
            tri += [(i, j, n + j), (i, n + j, n + i), (j, i, 2 * n + i), (j, 2 * n + i, 2 * n + j)]
        tri += [[3 * n + k for k in t] for t in cap] + [[4 * n + k for k in t[::-1]] for t in cap]
        face = lambda s: 0.35 * miter @ self.A[:2] + s * self.A[2]
        vn = np.concatenate([miter @ self.A[:2], face(1), face(-1), face(1), face(-1)])
        return verts, np.array(tri), vn


class Tube(_Mesh):
    """Corno, zanna, unghia: sezione tonda che si affina fino a una punta vera."""

    def __init__(self, path, radii, paint, sides=10, line=0.034, uv=1.0):
        self.path, self.radii, self.sides = np.asarray(path, float), np.asarray(radii, float), sides
        super().__init__(chain(self.path, self.radii), paint, 0, line=line, uv=uv)

    def build(self):
        p, r, m = self.path, self.radii, self.sides
        d = np.gradient(p, axis=0)
        d /= np.linalg.norm(d, axis=1)[:, None]
        side = np.cross(d[0], (0, 0, 1) if abs(d[0, 2]) < 0.9 else (0, 1, 0))
        t = np.arange(m) * 2 * np.pi / m
        rows, out = [], []
        for i in range(len(p)):
            side = side - d[i] * (side @ d[i])
            side /= np.linalg.norm(side)
            ring = np.cos(t)[:, None] * side + np.sin(t)[:, None] * np.cross(d[i], side)
            rows.append(p[i] + r[i] * ring)
            out.append(ring)
        tip = p[-1] + d[-1] * r[-1] * 1.2
        base = p[0] - d[0] * r[0] * 0.3
        verts = np.concatenate(rows + [[tip, base]])
        vn = np.concatenate(out + [[d[-1], -d[0]]])
        tri, k = [], len(p) * m
        for i in range(len(p) - 1):
            for j in range(m):
                a, b, c, e = i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j
                tri += [(a, b, c), (a, c, e)]
        for j in range(m):
            tri += [((len(p) - 1) * m + j, (len(p) - 1) * m + (j + 1) % m, k), ((j + 1) % m, j, k + 1)]
        return verts, np.array(tri), vn


# ---------- colori ----------
def flat(c):
    return lambda P, N: np.tile(c, (len(P), 1))


def fade(c0, c1, a, b):
    """Sfumatura da c0 a c1 andando dal punto a al punto b."""
    a, b = V(*a), V(*b)
    return lambda P, N: mix(c0, c1, (P - a) @ (b - a) / ((b - a) @ (b - a)))


def rings(c0, c1, step=0.13, axis=1):
    """Anelli (corna, zanne, code a strisce)."""
    return lambda P, N: mix(c0, c1, soft(0.15, np.abs((P[:, axis] / step) % 1 - 0.5), 0.1))


def spot(col, P, center, rx, ry, color, edge=0.25, front=None):
    """Macchia ovale vista di fronte (x, y): guance, chiazze, pancia."""
    m = soft(1.0, np.hypot((P[:, 0] - center[0]) / rx, (P[:, 1] - center[1]) / ry), edge)
    if front is not None:
        m = m * (P[:, 2] > front)
    return mix(col, color, m)


def cheeks(col, P, x, y, rx=0.25, ry=0.15, color=PINK, front=0.2):
    """Guance rosa con due trattini di luce."""
    for d in (-1, 1):
        r = np.hypot((P[:, 0] - d * x) / rx, (P[:, 1] - y) / ry)
        col = mix(col, color, np.clip(1.25 - r, 0, 1) ** 0.6 * 0.95 * (P[:, 2] > front))
        for k in (-1, 1):
            u = P[:, 0] - d * x - k * 0.07 - (P[:, 1] - y - 0.02) * 0.5
            col = mix(col, rgb("FFD3E6"), soft(1.0, np.hypot(u / 0.022, (P[:, 1] - y - 0.02) / 0.055), 0.4) * (P[:, 2] > front))
    return col


def nostrils(col, P, x, y, rx=0.055, ry=0.042, front=0.55):
    for d in (-1, 1):
        u = P[:, 0] - d * x
        r = np.hypot(u / rx, (P[:, 1] - y - d * u * 0.25) / ry)
        col = mix(col, INK, soft(1.0, r, 0.3) * (P[:, 2] > front))
    return col


def mouth(col, P, y, w=0.27, depth=0.19, fang=True, front=0.55):
    """Sorriso a "w" aperto, con lingua e dentino. `y` = labbro, `w` = mezza larghezza."""
    x, py, f = P[:, 0], P[:, 1], P[:, 2] > front
    o = w * 0.7
    top = y - 0.05 * np.sin(np.clip(np.abs(x) / w, 0, 1) * np.pi) + 0.02 * (np.abs(x) / w) ** 2
    low = y - depth * np.sqrt(np.clip(1 - (x / o) ** 2, 0, 1))
    inside = (np.abs(x) < o) & (py < top) & (py > low) & f
    col = col.copy()
    col[inside] = rgb("7A1650")
    col[inside & (np.hypot(x / (o * 0.7), (py - y + depth * 0.95) / (depth * 0.45)) < 1)] = rgb("FF6C97")
    edge = np.minimum(np.abs(py - top) + np.maximum(np.abs(x) - w, 0), np.where(np.abs(x) < o, np.abs(py - low), 1))
    col = mix(col, INK, soft(0.022, edge, 0.012) * f)
    if fang:
        col[(np.abs(x - w * 0.41) < 0.037) & (py < top - 0.012) & (py > top - 0.085 + np.abs(x - w * 0.41) * 1.9) & f] = IVORY
    return col


# ---------- occhi ----------
def _eye_paint(c, A, rx, ry, d, low, glow):
    def paint(P, N):
        q = (P - c) @ A.T
        a, b = q[:, 0] / rx, q[:, 1] / ry
        r = np.hypot(a, b)
        col = mix(np.tile(WHITE, (len(P), 1)), rgb("C9C2F2"), (b - 0.2) / 0.8)
        ia, ib = a + d * 0.07, b + 0.02
        iris = np.hypot(ia / 0.83, ib / 0.84)
        grad = mix(rgb("120A2E"), low, (0.3 - ib) / 0.8)
        grad = mix(grad, glow, (-ib - 0.2) / 0.55)
        grad = mix(grad, rgb("FF9BE8"), soft(0.17, np.hypot(ia / 2.6, (ib + 0.66) / 0.9), 0.14))
        col = mix(col, grad, soft(1.0, iris, 0.035))
        col = mix(col, rgb("08041A"), soft(1.0, np.hypot(ia / 0.44, (ib - 0.06) / 0.5), 0.07))
        for ha, hb, hr in ((-0.27, 0.37, 0.27), (0.3, -0.34, 0.13), (-0.42, -0.02, 0.065)):
            col = mix(col, WHITE, soft(1.0, np.hypot((a - ha) / hr, (b - hb) / (hr * 0.95)), 0.09))
        return mix(col, INK, soft(-0.9, -r - 0.05 * np.clip(b, 0, 1), 0.035))  # orlo, piu' spesso sopra

    return paint


def _lid_paint(c, A, rx, ry, skin):
    def paint(P, N):
        q = (P - c) @ A.T
        a, b = q[:, 0] / rx, q[:, 1] / ry
        arc = np.abs(b - (0.02 - 0.55 * a * a))  # occhio felice ^
        return mix(skin(P, N), INK, soft(0.1, arc, 0.04) * soft(0.78, np.abs(a), 0.06))

    return paint


def eyes(head, x, y, skin, rx=0.34, ry=0.41, start_z=0.1, iris=("3B1C8C", "A24BFF"), forward=0.45):
    """Occhioni appoggiati sulla forma `head` e le loro palpebre. -> (blob per la testa, blob per `palpebre`).

    `skin` = la funzione che dipinge la testa: cosi' le palpebre chiuse hanno guance e sfumature giuste.
    """
    open_, lids = [], []
    for d in (-1, 1):
        c = ray(head, (d * x, y, start_z), (0, 0, 1))
        n = normals(head, c[None])[0] * (1 - forward) + V(0, 0, forward)
        A = frame(n)
        open_.append(Patch(head, c, A, rx, ry, _eye_paint(c, A, rx, ry, d, rgb(iris[0]), rgb(iris[1])), uv=2.4))
        lids.append(Patch(head, c, A, rx + 0.025, ry + 0.025, _lid_paint(c, A, rx, ry, skin), lift=0.028, uv=1.0, rings=4, seg=22, shade=True))
        lids[-1].nsdf = head
    return open_, lids


def hide_lids(lids, head):
    """Di quanto spostare le palpebre perche' a riposo stiano dentro la testa (chiamare dopo aver creato gli occhi)."""
    pts = []
    for b in lids:
        bpy.data.objects.remove(b.mesh())  # qui servono solo i punti
        pts.append(b.V)
    pts = np.concatenate(pts)
    for direction in ((0, 0, -1), (0, -0.4, -1), (0, 0.4, -1), (0, -1, -1), (0, 1, -1)):
        u = V(*direction) / np.linalg.norm(direction)
        for dist in np.arange(0.2, 1.01, 0.04):
            if head(pts + u * dist).max() < -0.02:
                return tuple(u * dist)
    raise AssertionError("le palpebre non si nascondono nella testa: occhi piu' piccoli, piu' davanti o testa piu' grande")


# ---------- zampe ----------
def claws(points, size=0.06, color=IVORY, down=0.055):
    return [Tube([V(*p), V(*p) + V(0, -down, size * 1.8) * 0.55, V(*p) + V(0, -down, size * 1.8)], (size, size * 0.65, 0.014), flat(color), sides=6, line=0) for p in points]


def paw(d, skin, x=0.6, z=0.22, rx=0.35, rz=0.46, pad=PINK, tris=300):
    """Zampa grande di chi sta seduto: coscia, piede con tre dita e unghie."""
    cx = d * x
    s = ell((cx, 0.23, z), (rx, 0.25, rz)).add(ell((d * (x + 0.02), 0.46, z - 0.32), (rx - 0.02, 0.36, 0.4)), 0.14)
    for k in (-1, 0, 1):
        s = s.add(ell((cx + k * rx * 0.54, 0.14, z + rz * 0.87 - 0.04 * abs(k)), (0.12, 0.13, 0.13)), 0.035)

    def paint(P, N):
        r = np.hypot((P[:, 0] - cx) / 0.14, (P[:, 2] - z - 0.08) / 0.2)
        return mix(skin(P, N), pad, soft(1.0, r, 0.2) * (P[:, 1] < 0.04))

    pts = [V(cx + k * rx * 0.54, 0.13, z + rz * 1.09 - 0.04 * abs(k)) for k in (-1, 0, 1)]
    return [Blob(s.floor(0.0), paint, tris, h=0.024)] + claws(pts)


def leg(d, z, skin, x=0.6, top=0.9, r=0.33, nail=IVORY, tris=240):
    """Zampa a colonna di un quadrupede (in cima deve affondare nel corpo)."""
    cx = d * x
    s = chain([(cx, top, z), (cx, 0.2, z + 0.02)], [r * 0.92, r]).add(ell((cx, 0.17, z + 0.08), (r * 1.08, 0.2, r * 1.15)), 0.1)
    toes = [Blob(ell((cx + k * r * 0.55, 0.1, z + 0.08 + r * 1.1 - 0.05 * abs(k)), (0.085, 0.095, 0.06)), flat(nail), 30, line=0, h=0.016, ao=False) for k in (-1, 0, 1)]
    return [Blob(s.floor(0.0), skin, tris, h=0.024)] + toes


def arm(d, skin, shoulder, elbow, hand, r=0.17, tris=110, nail=IVORY):
    """Braccino con tre unghie (`shoulder`, `elbow`, `hand` gia' dal lato giusto)."""
    out = [Blob(chain([shoulder, elbow, hand], [r, r * 0.9, r]), skin, tris, line=0.033, h=0.022)]
    return out + claws([V(*hand) + V(k * r * 0.5, -0.02, r * 0.85) for k in (-1, 0, 1)], 0.045, nail, 0.05)


# ---------- corna, orecchie, punte ----------
def horn(a, b, c, r=0.2, paint=None, tris=90):
    paint = paint or rings(IVORY, rgb("FFE0B0"), 0.14)
    return Tube(curve(a, b, c, 7), np.linspace(r, r * 0.3, 7), paint, sides=int(np.clip(tris // 10, 8, 12)))


def spike(base, tip, r=0.15, color=GOLD, dark=GOLD_D, lean=(0, 0, 0), tris=60):
    a, b = V(*base), V(*tip)
    path = curve(a, (a + b) / 2 + V(*lean), b, 5)
    return Tube(path, np.linspace(r, r * 0.22, 5), fade(dark, color, a, b), sides=int(np.clip(tris // 8, 6, 12)), line=0.03)


def ear(kind, d, root, skin, inner=PINK, size=1.0, tris=90):
    """Orecchio: "punta" (gatto, volpe), "tondo" (topo, elefante), "pinna" (drago, pesce)."""
    o = V(*root)
    A = frame((d * -0.35, 0, 1))
    if d < 0:
        A = A * np.array((-1, 1, 1))[:, None]
    outlines = {
        "punta": [(-0.05, -0.2), (-0.02, 0.22), (0.5, 0.72), (0.52, 0.18), (0.36, -0.14)],
        "tondo": [(0.55 * np.cos(t) + 0.42, 0.55 * np.sin(t)) for t in np.linspace(0, 2 * np.pi, 16, endpoint=False)],
        "pinna": [(0, 0.2), (0.28, 0.31), (0.56, 0.36), (0.45, 0.06), (0.26, -0.15), (0, -0.2)],
    }
    mid = {"punta": (0.27, 0.16, 0.16, 0.24), "tondo": (0.45, 0.0, 0.36, 0.38), "pinna": (0.28, 0.1, 0.2, 0.11)}[kind]
    shape_ = plate(o, A, np.array(outlines[kind]) * size, 0.15, 0.06)

    def paint(P, N):
        q = (P - o) @ A.T / size
        r = np.hypot((q[:, 0] - mid[0]) / mid[2], (q[:, 1] - mid[1]) / mid[3])
        return mix(skin(P, N), inner, soft(1.0, r, 0.2) * (q[:, 2] > 0))

    return Blob(shape_, paint, tris, line=0.034, h=0.022)


# ---------- code ----------
def tail(path, r0, r1, paint, tris=300):
    """Coda lungo `path` (lista di punti, vedi `lib.curve`)."""
    return Blob(chain(path, np.linspace(r0, r1, len(path))), paint, tris)


def spade(tip, face=(-0.15, -0.1, 1), up=(-0.4, 1, 0.1), size=1.0, color=GOLD, dark=GOLD_D, tris=140):
    """Punta a freccia (draghi, diavoletti)."""
    pts = np.array([(0, 0.04), (0.38, -0.12), (0.24, 0.24), (0, 0.72), (-0.24, 0.24), (-0.38, -0.12)]) * size
    o = V(*tip)
    return Slab(o, frame(face, up), pts, 0.15, fade(dark, color, o, o + V(0, 0.45 * size, 0)), shade=False)


def tuft(center, r, color, tris=150):
    """Ciuffo a nuvola (coda, testa, neve, lana)."""
    c = V(*center)
    s = ell(c, (r, r * 0.9, r))
    for dx, dy, dz in ((0.8, 0.1, 0.2), (-0.8, 0.0, 0.1), (0.2, 0.8, -0.1), (-0.3, 0.5, 0.6), (0.4, -0.3, 0.6), (0, 0.1, -0.8)):
        s = s.add(ell(c + V(dx, dy, dz) * r, (r * 0.55,) * 3), r * 0.15)
    return Blob(s, fade(color * V(0.82, 0.87, 1.0), color, c - V(0, r, 0), c + V(0, r, 0)), tris, h=0.022)


# ---------- ali e pinne ----------
def _wing_frame(d, root, sweep):
    o = V(*root)
    u, v = V(d * np.cos(sweep), 0, -np.sin(sweep)), V(0, 1, 0)
    return o, u, v, np.array((u, v, np.cross(u, v)))


def wing(d, root, skin, color, tip, size=1.0, sweep=0.34, claw=True, tris=180):
    """Ala a membrana con osso e artiglio (draghi, pipistrelli)."""
    o, u, v, A = _wing_frame(d, root, sweep)
    P2 = lambda x, y: o + (u * x + v * y) * size
    outline = np.array([(0, 0.06), (0.3, 0.86), (0.92, 1.5), (1.74, 1.6), (1.48, 1.08), (1.68, 0.46), (1.2, 0.52), (1.04, -0.04), (0.68, 0.14), (0.32, -0.28), (0, -0.16)]) * size

    def paint(P, N):
        q = (P - o) @ A.T / size
        col = mix(color, tip, (np.hypot(q[:, 0], q[:, 1]) - 0.45) / 1.0)
        for end in ((1.68, 0.46), (1.04, -0.04)):  # nervature
            a, b = np.array((0.55, 0.85)), np.array(end)
            t = np.clip((q[:, :2] - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
            col = mix(col, color * 0.75, soft(0.09, np.linalg.norm(q[:, :2] - a - t[:, None] * (b - a), axis=1), 0.08) * 0.8)
        return col

    bone = chain([P2(0, 0), P2(0.28, 0.88), P2(0.9, 1.5), P2(1.74, 1.61)], np.array([0.15, 0.12, 0.085, 0.04]) * size)
    out = [Slab(o, A, outline, 0.085, paint, line=0.033, uv=0.9), Blob(bone, skin, 100, line=0.033, h=0.022)]
    if claw:
        # l'unghia nasce DENTRO l'osso, sulla sua piega
        path = curve(P2(0.9, 1.45), P2(0.93, 1.74), P2(1.07, 1.85), 6)
        out.append(Tube(path, np.linspace(0.07, 0.018, 6) * size, flat(IVORY), sides=8, line=0.022))
    return out


def feathers(d, root, color, tip, size=1.0, sweep=0.3, n=4, tris=90):
    """Ala piumata: penne a ventaglio, dalla piu' alta alla piu' bassa."""
    o, u, v, _ = _wing_frame(d, root, sweep)
    out = []
    for i in range(n):
        angle = 0.75 - i * 0.42
        length = (1.55 - i * 0.2) * size
        end = o + (u * np.cos(angle) + v * np.sin(angle)) * length
        axis = (end - o) / length
        side = np.cross(V(0, 0, 1), axis)
        side /= np.linalg.norm(side)
        A = np.array((axis, side, np.cross(axis, side)))
        s = ell(o + axis * length * 0.55 + V(0, 0, -0.04 * i), (length * 0.52, 0.2 * size, 0.09), A)
        out.append(Blob(s, fade(color, tip, o + axis * length * 0.4, end), tris, line=0.03, h=0.022))
    return out


def fin(root, face, up, outline, color, tip, tris=140, thick=0.1):
    """Pinna piatta di contorno libero `outline` = [(destra, su), ...]."""
    o = V(*root)
    A = frame(face, up)
    far = max(np.hypot(*p) for p in outline)
    paint = lambda P, N: mix(color, tip, (np.linalg.norm(P - o, axis=1) / far - 0.3) / 0.6)
    return Blob(plate(o, A, outline, thick, 0.035), paint, tris, line=0.032, h=0.022)


# ---------- forme speciali ----------
def spiral(center, r, turns=1.5, thick=0.12, color=GOLD, axis="z", tris=160):
    """Ricciolo (code di cavalluccio, corna d'ariete). axis = l'asse attorno a cui gira."""
    t = np.linspace(0, 1, 28)
    a, rr = t * turns * 2 * np.pi, r * (1 - 0.75 * t)
    x, y = rr * np.cos(a), rr * np.sin(a)
    zero = 0 * x
    pts = V(*center) + np.stack({"x": (zero, y, x), "y": (x, zero, y), "z": (x, y, zero)}[axis], 1)
    return Blob(chain(pts, np.linspace(thick, thick * 0.35, len(t))), flat(color), tris, line=0.03, h=0.02)


def crystal(base, tip, r, color, light=WHITE, tris=40):
    """Cristallo sfaccettato a sei lati."""
    a, b = V(*base), V(*tip)
    axis = (b - a) / np.linalg.norm(b - a)
    A = frame(axis, (0, 0, 1) if abs(axis[2]) < 0.9 else (0, 1, 0))
    L = np.linalg.norm(b - a)

    def f(p):
        q = (p - a) @ A.T
        hex_ = np.max([np.abs(q[:, 0] * np.cos(k) + q[:, 1] * np.sin(k)) for k in (0, np.pi / 3, 2 * np.pi / 3)], 0)
        h = q[:, 2]
        return np.maximum.reduce((hex_ - r * np.minimum(1, (L - h) / (L * 0.4)), -h, h - L)) * 0.8

    shape_ = S(f, np.minimum(a, b) - r * 1.3, np.maximum(a, b) + r * 1.3)

    def paint(P, N):
        k = np.abs((np.arctan2((P - a) @ A[1], (P - a) @ A[0]) / (np.pi / 3)) % 2 - 1)
        return mix(mix(color, light, (P - a) @ axis / L - 0.35), color * 0.7, soft(0.45, k, 0.1) * 0.6)

    return Blob(shape_, paint, tris, line=0.028, h=0.016)


def glow(sdf, color, tris=80, h=0.02):
    """Parte luminosa: colore pieno e chiaro, senza ombre (mettila in un pezzo con "neon": True per farla brillare)."""
    return Blob(sdf, lambda P, N: mix(color, WHITE, np.clip(N[:, 1], 0, 1) * 0.5), tris, line=0, h=h, ao=False, shade=False)
