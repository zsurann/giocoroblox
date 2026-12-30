"""Motore dei pet: forme morbide (SDF), atlanti cotti, contorno di geometria, versione lontana, resa, GLB.

Tutto e' in coordinate Roblox (X destra, Y su, +Z avanti); in Blender (x, y, z) diventa (x, -z, y).
La resa imita Roblox: texture, luce lambertiana, facce posteriori scartate. Nient'altro.
"""

import math
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector
from PIL import Image, ImageDraw

SIZE = 1024
INK = np.array((34, 16, 58)) / 255


def rgb(h):
    return np.array([int(h[i : i + 2], 16) for i in (0, 2, 4)]) / 255


def mix(a, b, t):
    t = np.clip(t, 0, 1)[..., None]
    return a * (1 - t) + b * t


def soft(edge, x, w=0.012):
    """0 -> 1 quando x scende sotto edge (maschera morbida)."""
    return np.clip((edge - x) / w + 0.5, 0, 1)


def V(*a):
    return np.array(a, float)


# ---------- forme ----------
class S:
    def __init__(self, f, lo, hi):
        self.f, self.lo, self.hi = f, np.asarray(lo, float), np.asarray(hi, float)

    def __call__(self, p):
        return self.f(p)

    def add(self, o, k=0.0):
        def f(p):
            a, b = self.f(p), o.f(p)
            h = np.maximum(k - np.abs(a - b), 0) if k else 0
            return np.minimum(a, b) - (h * h / (4 * k) if k else 0)

        return S(f, np.minimum(self.lo, o.lo) - k / 4, np.maximum(self.hi, o.hi) + k / 4)

    def floor(self, y=0.0):
        return S(lambda p: np.maximum(self.f(p), y - p[:, 1]), np.maximum(self.lo, (-1e9, y, -1e9)), self.hi)


def frame(n, up=(0, 1, 0)):
    """Righe: destra, su, avanti."""
    n = np.asarray(n, float) / np.linalg.norm(n)
    u = np.cross(up, n)
    u /= np.linalg.norm(u)
    return np.array((u, np.cross(n, u), n))


def ell(c, r, axes=None):
    c, r = np.asarray(c, float), np.asarray(r, float)
    R = np.eye(3) if axes is None else axes

    def f(p):
        q = (p - c) @ R.T
        a, b = np.linalg.norm(q / r, axis=1), np.linalg.norm(q / r**2, axis=1)
        return a * (a - 1) / np.maximum(b, 1e-9)

    ext = np.abs(R.T) @ r
    return S(f, c - ext, c + ext)


def chain(pts, radii):
    """Tubo a raggio variabile lungo una spezzata."""
    pts, radii = np.asarray(pts, float), np.asarray(radii, float)

    def f(p):
        best = np.full(len(p), 1e9)
        for a, b, ra, rb in zip(pts[:-1], pts[1:], radii[:-1], radii[1:]):
            ab = b - a
            t = np.clip((p - a) @ ab / (ab @ ab), 0, 1)
            best = np.minimum(best, np.linalg.norm(p - a - t[:, None] * ab, axis=1) - (ra + (rb - ra) * t))
        return best

    return S(f, (pts - radii[:, None]).min(0), (pts + radii[:, None]).max(0))


def curve(a, b, c, n=8):
    t = np.linspace(0, 1, n)[:, None]
    return (1 - t) ** 2 * V(*a) + 2 * t * (1 - t) * V(*b) + t * t * V(*c)


def plate(origin, axes, poly, thick, round_=0.025):
    """Poligono 2D (nel piano destra/su di axes) estruso e arrotondato."""
    o, P = np.asarray(origin, float), np.asarray(poly, float)

    def f(p):
        q = (p - o) @ axes.T
        x = q[:, :2]
        d = np.full(len(p), 1e9)
        inside = np.zeros(len(p), bool)
        for a, b in zip(P, np.roll(P, -1, 0)):
            e, w = b - a, x - a
            t = np.clip(w @ e / (e @ e), 0, 1)
            d = np.minimum(d, ((w - t[:, None] * e) ** 2).sum(1))
            cond = (x[:, 1] >= a[1]) != (x[:, 1] >= b[1])
            cross = e[0] * w[:, 1] - e[1] * w[:, 0]
            inside ^= cond & ((cross > 0) == (e[1] > 0))
        d2 = np.sqrt(d) * np.where(inside, -1, 1) + round_
        d3 = np.abs(q[:, 2]) - thick / 2 + round_
        out = np.hypot(np.maximum(d2, 0), np.maximum(d3, 0))
        return out + np.minimum(np.maximum(d2, d3), 0) - round_

    pts = np.array([o + x * axes[0] + y * axes[1] for x, y in P])
    return S(f, pts.min(0) - thick, pts.max(0) + thick)


def normals(s, p, e=0.004):
    n = np.stack([s(p + d) - s(p - d) for d in np.eye(3) * e], 1)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)


def ray(s, origin, direction):
    """Primo punto fuori dalla forma partendo da un punto interno."""
    o, d = np.asarray(origin, float), np.asarray(direction, float)
    t = np.linspace(0, 4, 2000)
    p = o + t[:, None] * d / np.linalg.norm(d)
    return p[np.argmax(s(p) > 0)]


def surface_nets(s, h):
    lo, hi = s.lo - 3 * h, s.hi + 3 * h
    axes = [np.arange(lo[i], hi[i] + h, h) for i in range(3)]
    grid = np.stack(np.meshgrid(*axes, indexing="ij"), -1)
    shape = grid.shape[:3]
    f = s(grid.reshape(-1, 3)).reshape(shape)
    inside = f < 0
    corners = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]
    cut = lambda a, c: a[c[0] : shape[0] - 1 + c[0], c[1] : shape[1] - 1 + c[1], c[2] : shape[2] - 1 + c[2]]
    count = sum(cut(inside, c).astype(int) for c in corners)
    active = (count > 0) & (count < 8)
    cells = np.argwhere(active)
    val = np.stack([cut(f, c)[active] for c in corners], 1)
    acc, num = np.zeros((len(cells), 3)), np.zeros(len(cells))
    for a, ca in enumerate(corners):
        for axis in range(3):
            if ca[axis]:
                continue
            b = a + (4, 2, 1)[axis]
            m = (val[:, a] < 0) != (val[:, b] < 0)
            t = val[m, a] / (val[m, a] - val[m, b])
            q = np.tile(np.array(ca, float), (m.sum(), 1))
            q[:, axis] = t
            acc[m] += q
            num[m] += 1
    verts = lo + (cells + acc / num[:, None]) * h
    ids = np.full(active.shape, -1)
    ids[active] = np.arange(len(cells))
    faces = []
    for d in range(3):
        u, v = (d + 1) % 3, (d + 2) % 3
        diff = np.diff(inside.astype(np.int8), axis=d) != 0
        e = np.argwhere(diff)
        e = e[(e[:, u] > 0) & (e[:, v] > 0) & (e[:, u] < shape[u] - 1) & (e[:, v] < shape[v] - 1)]
        du, dv = np.eye(3, dtype=int)[u], np.eye(3, dtype=int)[v]
        q = np.stack([ids[tuple((e - o).T)] for o in (du + dv, dv, 0 * du, du)], 1)
        flip = ~inside[tuple(e.T)]
        q[flip] = q[flip][:, ::-1]
        faces.append(q)
    return verts, np.concatenate(faces)


B = lambda p: (p[0], -p[2], p[1])
DRAFT = False


def draft():
    """Bozza: griglia rada, texture piccola, niente occlusione. Solo per guardare le forme."""
    global DRAFT, SIZE
    DRAFT, SIZE = True, 512


def relax(sdf, p, tri, steps=4):
    """Triangoli tutti simili: la sagoma viene tonda a parita' di numero."""
    edges = np.concatenate((tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]))
    for _ in range(steps):
        acc, num = np.zeros_like(p), np.zeros(len(p))
        for a, b in ((0, 1), (1, 0)):
            np.add.at(acc, edges[:, a], p[edges[:, b]])
            np.add.at(num, edges[:, a], 1)
        n = normals(sdf, p)
        d = acc / np.maximum(num, 1)[:, None] - p
        p = p + 0.55 * (d - (d * n).sum(1)[:, None] * n)
        p = p - normals(sdf, p) * sdf(p)[:, None]
    return p


def link(name, verts, tri):
    me = bpy.data.meshes.new(name)
    me.from_pydata([B(v) for v in verts], [], tri.tolist())
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    return ob


class Blob:
    """Un volume di un pezzo: forma, colore(P, N), triangoli, spessore del contorno, peso in texture."""

    own_uv = None  # i Patch hanno le loro UV
    nsdf = None  # forma da cui prendere le normali in cottura (palpebre: quelle della testa, niente stacco)

    def __init__(self, sdf, paint, tris, line=0.04, uv=1.0, h=0.028, ao=True, shade=True, keep=None, front=False):
        self.sdf, self.paint, self.tris, self.line, self.uv = sdf, paint, tris, line, uv
        self.h, self.ao, self.shade = h, ao, shade
        self.keep, self.front = keep, front  # keep(P): vertici che si vedono; front: muso in un'isola sola

    def mesh(self):
        verts, quads = surface_nets(self.sdf, self.h * (1.6 if DRAFT else 1))
        me = bpy.data.meshes.new("m")
        me.from_pydata([B(v) for v in verts], [], quads.tolist())
        ob = bpy.data.objects.new("b", me)
        bpy.context.collection.objects.link(ob)
        m = ob.modifiers.new("d", "DECIMATE")
        m.ratio = min(1.0, self.tris / (2 * len(quads)))
        m.use_collapse_triangulate = True
        dg = bpy.context.evaluated_depsgraph_get()
        out = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        ob.modifiers.clear()
        ob.data = out
        co = np.array([v.co for v in out.vertices])
        p = np.stack((co[:, 0], co[:, 2], -co[:, 1]), 1)
        tri = np.array([list(f.vertices) for f in out.polygons])
        p = relax(self.sdf, p, tri)
        for v, q in zip(out.vertices, p):
            v.co = B(q)
        if self.keep:  # via il retro che nessuno vede (occhi, palpebre)
            tri = tri[self.keep(p)[tri].any(1)]
            used = np.unique(tri)
            tri, p = np.searchsorted(used, tri), p[used]
            out = bpy.data.meshes.new("k")
            out.from_pydata([B(q) for q in p], [], tri.tolist())
            ob.data = out
        self.ob, self.V, self.F = ob, p, tri
        return ob


class Patch(Blob):
    """Ellisse appoggiata sulla pelle (occhi, palpebre): segue la testa, leggero bombato, mai tagliata dal muso."""

    def __init__(self, base, c, A, rx, ry, paint, lift=0.012, bulge=0.045, uv=1.0, rings=5, seg=24, shade=False):
        self.base, self.c, self.A, self.r = base, c, A, (rx, ry)

        def height(p):
            q = (p - c) @ A.T
            return lift + bulge * np.clip(1 - (q[:, 0] / rx) ** 2 - (q[:, 1] / ry) ** 2, 0, 1)

        self.height = height
        ext = np.full(3, max(rx, ry) + 0.1)
        sdf = S(lambda p: base(p) - height(p), c - ext - 0.2, c + ext + 0.2)
        super().__init__(sdf, paint, 0, line=0, uv=uv, ao=False, shade=shade)
        self.rings, self.seg = rings, seg

    def mesh(self):
        R_, S_ = (self.rings, self.seg) if not DRAFT else (4, 18)
        ab = [(0.0, 0.0)] + [(k / R_ * math.cos(t), k / R_ * math.sin(t)) for k in range(1, R_ + 1) for t in np.arange(S_) * 2 * math.pi / S_]
        ab = np.array(ab)
        start = self.c + ab[:, :1] * self.r[0] * self.A[0] + ab[:, 1:] * self.r[1] * self.A[1] + 0.8 * self.A[2]
        t = np.linspace(0, 1.6, 320)
        rays = start[:, None] - t[None, :, None] * self.A[2]
        d = self.base(rays.reshape(-1, 3)).reshape(len(ab), -1)
        i = np.argmax(d < 0, 1)
        k = np.arange(len(ab))
        hit = t[i - 1] + (t[i] - t[i - 1]) * d[k, i - 1] / (d[k, i - 1] - d[k, i])
        p = start - hit[:, None] * self.A[2]
        p = p + normals(self.base, p) * self.height(p)[:, None]
        at = lambda k, j: 1 + (k - 1) * S_ + j % S_
        tri = [(0, at(1, j), at(1, j + 1)) for j in range(S_)]
        for k in range(1, R_):
            for j in range(S_):
                tri += [(at(k, j), at(k + 1, j), at(k + 1, j + 1)), (at(k, j), at(k + 1, j + 1), at(k, j + 1))]
        self.V, self.F, self.own_uv = p, np.array(tri), ab * (self.r[0], self.r[1])
        self.ob = link("p", p, self.F)
        return self.ob


# ---------- atlante ----------
def unwrap(blobs):
    def select(which):
        bpy.ops.object.select_all(action="DESELECT")
        for b in which:
            b.ob.select_set(True)
        bpy.context.view_layer.objects.active = which[0].ob
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")

    for b in blobs:
        b.ob.data.uv_layers.new(name="uv")
    free = [b for b in blobs if b.own_uv is None]
    select(free)
    bpy.ops.uv.smart_project(angle_limit=math.radians(70), island_margin=0.003)
    bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode="OBJECT")
    loops_of = lambda b: np.array([list(p.loop_indices) for p in b.ob.data.polygons])
    uv_of = lambda b: np.array([d.vector for d in b.ob.data.uv_layers[0].uv])[loops_of(b)]
    area2 = lambda t: np.abs(np.linalg.det(np.stack((t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), 1))).sum()
    area3 = lambda b: np.linalg.norm(np.cross(b.V[b.F][:, 1] - b.V[b.F][:, 0], b.V[b.F][:, 2] - b.V[b.F][:, 0]), axis=1).sum()
    density = math.sqrt(sum(area2(uv_of(b)) for b in free) / sum(area3(b) for b in free))
    for b in blobs:
        data = b.ob.data.uv_layers[0].uv
        if b.own_uv is not None:
            for p, f in zip(b.ob.data.polygons, b.F):
                for loop, v in zip(p.loop_indices, f):
                    data[loop].vector = 3 + b.own_uv[v] * density
        elif b.front:  # proiezione piana di cio' che guarda avanti: bocca e narici senza cuciture
            tri = b.V[b.F]
            n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
            own = math.sqrt(area2(uv_of(b)) / area3(b))
            loops = loops_of(b)
            for f in np.flatnonzero(n[:, 2] > 0.3 * np.linalg.norm(n, axis=1)):
                for loop, v in zip(loops[f], b.F[f]):
                    data[loop].vector = (5 + b.V[v, 0] * own, b.V[v, 1] * own)
        for d in data:
            d.vector *= b.uv
    select(blobs)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    for b in blobs:
        b.UV = uv_of(b) * 0.97  # angolo libero per l'inchiostro


def bake(blobs, path, grey_path=None):
    pos, nor = np.zeros((SIZE, SIZE, 3)), np.zeros((SIZE, SIZE, 3))
    who = np.full((SIZE, SIZE), -1)
    best = np.full((SIZE, SIZE), -1e9)
    for i, b in enumerate(blobs):
        vn = normals(b.sdf, b.V)
        for f, uv in zip(b.F, b.UV):
            t = uv * SIZE - 0.5
            lo = np.maximum(np.floor(t.min(0)).astype(int) - 1, 0)
            hi = np.minimum(np.ceil(t.max(0)).astype(int) + 2, SIZE)
            x, y = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
            e1, e2 = t[1] - t[0], t[2] - t[0]
            det = e1[0] * e2[1] - e1[1] * e2[0]
            if abs(det) < 1e-9:
                continue
            dx, dy = x - t[0, 0], y - t[0, 1]
            w1, w2 = (dx * e2[1] - dy * e2[0]) / det, (e1[0] * dy - e1[1] * dx) / det
            w = np.stack((1 - w1 - w2, w1, w2), -1)
            score = w.min(-1)
            m = (score > -0.3) & (score > best[y, x])
            xx, yy, ww = x[m], y[m], w[m]
            best[yy, xx] = np.minimum(score[m], 0)
            who[yy, xx] = i
            ww = np.clip(ww, -0.15, 1.15)
            pos[yy, xx] = ww @ b.V[f]
            nor[yy, xx] = ww @ vn[f]
    img = np.zeros((SIZE, SIZE, 3))
    for i, b in enumerate(blobs):
        m = who == i
        assert m.any(), f"texture vuota: il volume {i} non ha pixel"
        P = pos[m] - normals(b.sdf, pos[m]) * b.sdf(pos[m])[:, None]
        N = normals(b.nsdf or b.sdf, P)
        col = b.paint(P, N)
        if b.ao and not DRAFT:
            occ = np.zeros(len(P))
            for d, w in ((0.05, 0.35), (0.12, 0.35), (0.26, 0.3)):
                q = P + N * d
                near = np.full(len(P), 1e9)
                for o in blobs:
                    if not o.ao:
                        continue
                    near_box = np.all((q > o.sdf.lo - d) & (q < o.sdf.hi + d), 1)
                    near[near_box] = np.minimum(near[near_box], o.sdf(q[near_box]))
                occ += w * np.clip((d - near) / d, 0, 1)
            col = col * (1 - np.clip(occ, 0, 1)[:, None] * 0.75 * (1 - V(0.55, 0.3, 0.75)))
        if b.shade:  # sfumatura: ombra viola in basso, luce calda in alto
            down = np.clip(-N[:, 1], 0, 1) * 0.5 + np.clip((1.3 - P[:, 1]) / 1.6, 0, 1) * 0.22
            col = col * (1 - down[:, None] * (1 - V(0.62, 0.45, 0.85)))
            top = np.clip(N @ V(-0.35, 0.8, 0.45), 0, 1) ** 3
            col = mix(col, np.minimum(col * 1.18 + V(0.09, 0.07, 0.09), 1), top)
        img[m] = col
    filled = who >= 0
    for _ in range(8):  # margine oltre le cuciture
        acc, num = np.zeros_like(img), np.zeros((SIZE, SIZE))
        for s, a in ((1, 0), (-1, 0), (1, 1), (-1, 1)):
            f = np.roll(filled, s, a)
            acc += np.roll(img, s, a) * f[..., None]
            num += f
        grow = ~filled & (num > 0)
        img[grow] = acc[grow] / num[grow, None]
        filled |= grow
    img[~filled] = INK
    img[-12:, -12:] = INK
    assert img[who >= 0].std() > 0.08, "texture piatta: l'atlante non ha contrasto"
    save = lambda a, f: Image.fromarray((np.clip(a, 0, 1)[::-1] * 255).astype(np.uint8)).save(f)
    save(img, path)
    if grey_path:  # stessa luce, senza tinta, contrasto pieno: la tinge la materia rara
        lum = img @ (0.3, 0.55, 0.15)
        lo, hi = np.percentile(lum[who >= 0], (3, 97))
        grey = np.clip((lum - lo) / (hi - lo), 0, 1) * 0.9 + 0.08
        grey[-12:, -12:] = 0.08
        save(np.repeat(grey[..., None], 3, 2), grey_path)


# ---------- pezzi ----------
def assemble(name, blobs, pivot, shift, mat):
    """Unisce i volumi in una sola mesh (piu' il guscio del contorno) con origine nel perno."""
    verts, faces, uvs, shell = [], [], [], 0
    ink = (1 - 6 / SIZE, 1 - 6 / SIZE)
    for b in blobs:
        base = len(verts)
        verts += list(b.V)
        faces += (b.F + base).tolist()
        uvs += b.UV.tolist()
        if b.line:
            if getattr(b, "vn", None) is not None:
                vn = b.vn
            elif b.sdf:
                vn = normals(b.sdf, b.V, 0.02)
            else:
                tri = b.V[b.F]
                fn = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
                vn = np.zeros_like(b.V)
                for k in range(3):
                    np.add.at(vn, b.F[:, k], fn)
                vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12)
            base = len(verts)
            verts += list(b.V + vn * b.line)
            faces += (b.F[:, ::-1] + base).tolist()
            uvs += [[ink] * 3] * len(b.F)
            shell += len(b.F)
    verts = np.array(verts)
    verts[:, 1] = np.maximum(verts[:, 1], -shift[1])  # niente sotto terra, contorno compreso
    pivot = V(*pivot)
    me = bpy.data.meshes.new(name)
    me.from_pydata([B(v + shift - pivot) for v in verts], [], faces)
    layer = me.uv_layers.new(name="uv")
    for d, c in zip(layer.uv, np.array(uvs).reshape(-1, 2)):
        d.vector = c
    me.materials.append(mat)
    for p in me.polygons:
        p.use_smooth = True
    ob = bpy.data.objects.new(name, me)
    ob.location = B(pivot)
    bpy.context.collection.objects.link(ob)
    for b in blobs:
        if b.ob:
            bpy.data.objects.remove(b.ob)
    allv = verts + shift
    return ob, len(faces), shell, allv.min(0), allv.max(0)


def build(pieces, out, far=True):
    """pieces: {nome: {pivot, blobs, parent?, hide?, neon?}} -> oggetti Blender, atlanti, versione lontana."""
    blobs = [b for p in pieces.values() for b in p["blobs"]]
    for b in blobs:
        b.mesh()
    unwrap(blobs)
    bake(blobs, out / "atlas.png", None if DRAFT else out / "atlas_grigio.png")
    mats = {False: toon("pet", image=out / "atlas.png"), True: toon("neon", image=out / "atlas.png", lit=False)}
    lod = lod_of([b for n, p in pieces.items() if n != "palpebre" for b in p["blobs"]], mats[False]) if far else None
    objs, stats = {}, {}
    for name, p in pieces.items():
        ob, tris, shell, lo, hi = assemble(name, p["blobs"], p["pivot"], V(*p.get("hide", (0, 0, 0))), mats[bool(p.get("neon"))])
        objs[name] = ob
        stats[name] = (tris, shell, lo, hi)
    return objs, stats, lod


class Far:
    def __init__(self, V_, F, UV, line):
        self.V, self.F, self.UV, self.line = V_, F, UV, line
        self.sdf = self.ob = None


def lod_of(blobs, mat, budget=1190):
    """Un pezzo solo e leggero per lontano: stesse UV, guscio solo sui volumi grandi."""
    exact = lambda b: getattr(b, "exact", False)  # mesh costruite a mano (ali, punte): gia' leggere, non si decimano
    big = [b for b in blobs if b.own_uv is not None or len(b.F) >= 50 or exact(b)]
    ratio = 0.14
    while True:
        parts = []
        for b in big:
            me = b.ob.data.copy()
            ob = bpy.data.objects.new("f", me)
            bpy.context.collection.objects.link(ob)
            for d, c in zip(me.uv_layers[0].uv, b.UV.reshape(-1, 2)):
                d.vector = c
            m = ob.modifiers.new("d", "DECIMATE")
            m.ratio = 1.0 if exact(b) else min(1.0, max(ratio, 14 / len(b.F)))
            m.use_collapse_triangulate = True
            out = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
            co = np.array([v.co for v in out.vertices])
            tri = np.array([list(f.vertices) for f in out.polygons])
            loops = np.array([list(f.loop_indices) for f in out.polygons])
            uv = np.array([d.vector for d in out.uv_layers[0].uv])[loops]
            bpy.data.objects.remove(ob)
            line = b.line * 1.25 if len(b.F) >= 150 or exact(b) else 0
            parts.append(Far(np.stack((co[:, 0], co[:, 2], -co[:, 1]), 1), tri, uv, line))
        total = sum(len(p.F) * (2 if p.line else 1) for p in parts)
        if total <= budget or ratio < 0.02:
            break
        ratio *= 0.85
    ob, tris, _, lo, hi = assemble("far", parts, (0, 0, 0), V(0, 0, 0), mat)
    return ob, tris, lo, hi


def report(stats):
    lo = np.min([s[2] for s in stats.values()], 0)
    hi = np.max([s[3] for s in stats.values()], 0)
    for n, (t, sh, a, b) in stats.items():
        print(f"{n:9s} {t:5d} tri (contorno {sh:5d})  misure {np.round(b - a, 2)} centro {np.round((a + b) / 2, 2)}")
    print(f"TOTALE {sum(s[0] for s in stats.values())} tri, {len(stats)} pezzi")
    print("ingombro", np.round(hi - lo, 3), "da", np.round(lo, 3), "a", np.round(hi, 3))


# ---------- materiale e resa ----------
LIGHT = Vector((-0.45, -0.7, 0.55)).normalized()  # in Blender: davanti, da sinistra, dall'alto


def toon(name, image=None, color=None, lit=True):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    t.nodes.clear()
    n = t.nodes.new
    if image:
        tex = n("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(str(image))
        source = tex.outputs["Color"]
    else:
        c = n("ShaderNodeRGB")
        c.outputs[0].default_value = color
        source = c.outputs[0]
    geo = n("ShaderNodeNewGeometry")
    dot = n("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    t.links.new(geo.outputs["Normal"], dot.inputs[0])
    dot.inputs[1].default_value = LIGHT
    ndl = n("ShaderNodeMath")
    ndl.operation = "MULTIPLY_ADD"
    ndl.use_clamp = True
    t.links.new(dot.outputs["Value"], ndl.inputs[0])
    ndl.inputs[1].default_value, ndl.inputs[2].default_value = 1, 0
    lum = n("ShaderNodeMath")
    lum.operation = "MULTIPLY_ADD"
    t.links.new(ndl.outputs[0], lum.inputs[0])
    lum.inputs[1].default_value, lum.inputs[2].default_value = (0.55, 0.6) if lit else (0.0, 1.1)
    mul = n("ShaderNodeVectorMath")
    mul.operation = "SCALE"
    t.links.new(source, mul.inputs[0])
    t.links.new(lum.outputs[0], mul.inputs["Scale"])
    em, tr, blend = n("ShaderNodeEmission"), n("ShaderNodeBsdfTransparent"), n("ShaderNodeMixShader")
    t.links.new(mul.outputs[0], em.inputs["Color"])
    t.links.new(geo.outputs["Backfacing"], blend.inputs[0])
    t.links.new(em.outputs[0], blend.inputs[1])
    t.links.new(tr.outputs[0], blend.inputs[2])
    t.links.new(blend.outputs[0], n("ShaderNodeOutputMaterial").inputs["Surface"])
    return m


def setup(res=512, samples=8):
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.samples = samples
    s.cycles.use_denoising = False
    s.cycles.use_adaptive_sampling = False
    s.cycles.transparent_max_bounces = 32
    s.cycles.filter_width = 1.2
    s.render.threads_mode, s.render.threads = "FIXED", 2
    s.render.use_persistent_data = True
    s.render.film_transparent = True
    s.view_settings.view_transform = "Standard"
    s.render.resolution_x = s.render.resolution_y = res
    if not s.camera:
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
        s.collection.objects.link(cam)
        s.camera = cam
    return s


def shoot(path, yaw=0, pitch=8, target=(0, 1.7, 0), dist=12.0, lens=85, res=None, aspect=1.0):
    s = bpy.context.scene
    if res:
        s.render.resolution_x, s.render.resolution_y = res, int(res / aspect)
    cam = s.camera
    cam.data.lens = lens
    y, p = math.radians(yaw), math.radians(pitch)
    d = Vector((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p)))
    t = Vector(B(target))
    cam.location = t + d * dist
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    s.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    return Image.open(path).convert("RGBA")


def backdrop(size, top=(120, 60, 220), bottom=(255, 120, 190), ground=None):
    w, h = size
    t = np.linspace(0, 1, h)[:, None, None]
    a = (np.array(top) * (1 - t) + np.array(bottom) * t) * np.ones((1, w, 1))
    img = Image.fromarray(a.astype(np.uint8)).convert("RGBA")
    if ground:
        layer = Image.new("RGBA", size)
        d = ImageDraw.Draw(layer)
        cx, cy, rx, ry = ground
        d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=(60, 10, 90, 90))
        img.alpha_composite(layer)
    return img


def screen(point):
    """Pixel di un punto Roblox nell'inquadratura corrente."""
    from bpy_extras.object_utils import world_to_camera_view

    s = bpy.context.scene
    bpy.context.view_layer.update()
    c = world_to_camera_view(s, s.camera, Vector(B(point)))
    return c.x * s.render.resolution_x, (1 - c.y) * s.render.resolution_y


def label(img, text, xy, size=26):
    from PIL import ImageFont

    d = ImageDraw.Draw(img)
    f = ImageFont.load_default(size)
    d.text(xy, text, font=f, fill="white", stroke_width=4, stroke_fill=(35, 15, 60), anchor="ma")


# ---------- uscita ----------
def export_glb(objs, path, atlas):
    """objs: {nome: oggetto}. Nei GLB la trasformazione e' quella di riposo."""
    m = bpy.data.materials.get("atlante") or bpy.data.materials.new("atlante")
    m.use_nodes, m.use_backface_culling = True, True  # DoubleSided spento: il contorno e' un guscio rovesciato
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(str(atlas))
    m.node_tree.links.new(tex.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
    for o in objs.values():
        o.data.materials[0] = m
    bpy.ops.object.select_all(action="DESELECT")
    for name, o in objs.items():
        o.name = name
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), use_selection=True, export_format="GLB", export_extras=True)
