"""Base comune dei pet: forme morbide (SDF), atlante cotto, contorno di geometria, animazioni, resa e uscita.

Tutto e' in coordinate Roblox (X destra, Y su, +Z avanti); in Blender (x, y, z) diventa (x, -z, y).
La resa imita Roblox: texture, luce lambertiana, facce posteriori scartate. Nient'altro.
"""

import json
import math
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector
from PIL import Image, ImageDraw

SIZE = 1024
INK = np.array((34, 16, 58)) / 255
FPS = 30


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


class Blob:
    """Un volume di un pezzo: forma, colore(P, N), triangoli, spessore del contorno, peso in texture."""

    def __init__(self, sdf, paint, tris, line=0.04, uv=1.0, h=0.028, ao=True, shade=True, keep=None, front=False):
        self.sdf, self.paint, self.tris, self.line, self.uv = sdf, paint, tris, line, uv
        self.h, self.ao, self.shade = h, ao, shade
        self.keep, self.front = keep, front  # keep(P): vertici che si vedono; front: muso in un'isola sola

    def mesh(self):
        verts, quads = surface_nets(self.sdf, self.h)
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
        for _ in range(2):  # i vertici tornano sulla superficie
            p -= normals(self.sdf, p) * self.sdf(p)[:, None]
        tri = np.array([list(f.vertices) for f in out.polygons])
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


# ---------- atlante ----------
def unwrap(blobs):
    bpy.ops.object.select_all(action="DESELECT")
    for b in blobs:
        b.ob.data.uv_layers.new(name="uv")
        b.ob.select_set(True)
    bpy.context.view_layer.objects.active = blobs[0].ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(70), island_margin=0.003)
    bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode="OBJECT")
    for b in blobs:
        data = b.ob.data.uv_layers[0].uv
        if b.front:  # proiezione piana di cio' che guarda avanti: bocca e narici senza cuciture
            tri = b.V[b.F]
            n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
            uv = np.array([d.vector for d in data])
            loops = np.array([list(p.loop_indices) for p in b.ob.data.polygons])
            area = lambda t: np.abs(np.linalg.det(np.stack((t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), 1)))
            density = math.sqrt(area(uv[loops]).sum() / np.linalg.norm(n, axis=1).sum())
            for f in np.flatnonzero(n[:, 2] > 0.3 * np.linalg.norm(n, axis=1)):
                for loop, v in zip(loops[f], b.F[f]):
                    data[loop].vector = (5 + b.V[v, 0] * density, b.V[v, 1] * density)
        for d in data:
            d.vector *= b.uv
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    for b in blobs:
        uv = np.array([d.vector for d in b.ob.data.uv_layers[0].uv]) * 0.97  # angolo libero per l'inchiostro
        loops = np.array([list(p.loop_indices) for p in b.ob.data.polygons])
        b.UV = uv[loops]


def bake(blobs, path):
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
        P = pos[m] - normals(b.sdf, pos[m]) * b.sdf(pos[m])[:, None]
        N = normals(b.sdf, P)
        col = b.paint(P, N)
        if b.ao:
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
    Image.fromarray((np.clip(img, 0, 1)[::-1] * 255).astype(np.uint8)).save(path)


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
            vn = normals(b.sdf, b.V, 0.02)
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
        bpy.data.objects.remove(b.ob)
    allv = verts + shift
    return ob, len(faces), shell, allv.min(0), allv.max(0)


def build(pieces, out):
    """pieces: {nome: {pivot, blobs, parent?, hide?}} -> oggetti Blender + atlante."""
    blobs = [b for p in pieces.values() for b in p["blobs"]]
    for b in blobs:
        b.mesh()
    unwrap(blobs)
    bake(blobs, out / "atlas.png")
    mat = toon("pet", image=out / "atlas.png")
    objs, stats = {}, {}
    for name, p in pieces.items():
        ob, tris, shell, lo, hi = assemble(name, p["blobs"], p["pivot"], V(*p.get("hide", (0, 0, 0))), mat)
        objs[name] = ob
        stats[name] = (tris, shell, lo, hi)
    return objs, stats


def report(stats):
    lo = np.min([s[2] for s in stats.values()], 0)
    hi = np.max([s[3] for s in stats.values()], 0)
    for n, (t, sh, a, b) in stats.items():
        print(f"{n:9s} {t:5d} tri (contorno {sh:5d})  misure {np.round(b - a, 2)} centro {np.round((a + b) / 2, 2)}")
    print(f"TOTALE {sum(s[0] for s in stats.values())} tri, {len(stats)} pezzi")
    print("ingombro", np.round(hi - lo, 3), "da", np.round(lo, 3), "a", np.round(hi, 3))


# ---------- materiale e resa ----------
LIGHT = Vector((-0.45, -0.7, 0.55)).normalized()  # in Blender: davanti, da sinistra, dall'alto


def toon(name, image=None, color=None):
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
    lum.inputs[1].default_value, lum.inputs[2].default_value = 0.55, 0.6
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


# ---------- animazioni ----------
def T(v):
    m = np.eye(4)
    m[:3, 3] = v
    return m


def R(rx=0, ry=0, rz=0):
    """Come CFrame.fromEulerAnglesXYZ (gradi)."""
    a, b, c = np.radians((rx, ry, rz))
    X = np.array(((1, 0, 0), (0, math.cos(a), -math.sin(a)), (0, math.sin(a), math.cos(a))))
    Y = np.array(((math.cos(b), 0, math.sin(b)), (0, 1, 0), (-math.sin(b), 0, math.cos(b))))
    Z = np.array(((math.cos(c), -math.sin(c), 0), (math.sin(c), math.cos(c), 0), (0, 0, 1)))
    m = np.eye(4)
    m[:3, :3] = X @ Y @ Z
    return m


def euler(m):
    b = math.asin(max(-1, min(1, m[0, 2])))
    return (math.degrees(math.atan2(-m[1, 2], m[2, 2])), math.degrees(b), math.degrees(math.atan2(-m[0, 1], m[0, 0])))


def ease(x):
    x = min(1, max(0, x))
    return x * x * (3 - 2 * x)


def keys(t, *kv):
    """Curva a chiavi (t, valore) con partenza e arrivo morbidi."""
    if t <= kv[0][0]:
        return kv[0][1]
    for (a, va), (b, vb) in zip(kv, kv[1:]):
        if t <= b:
            return va + (vb - va) * ease((t - a) / (b - a))
    return kv[-1][1]


wave = lambda t, n, lag=0.0: math.sin(2 * math.pi * (t / n - lag))


class Rig:
    """Pezzi e gerarchia: corpo, testa, palpebre, alaS, alaD, coda, zampaS, zampaD (S = lato -X)."""

    def __init__(self, pieces, lid):
        self.pieces, self.lid = pieces, V(*lid)

    def matrices(self, pose):
        done = {}

        def get(n):
            if n == "root":
                t, r = pose.get("root", ((0, 0, 0), (0, 0, 0)))
                c = V(0, 1.6, 0)
                return T(t) @ T(c) @ R(*r) @ T(-c)
            if n not in done:
                p = self.pieces[n]
                piv = V(*p["pivot"])
                t, r = pose.get(n, ((0, 0, 0), (0, 0, 0)))
                done[n] = get(p.get("parent", "root")) @ T(t) @ T(piv) @ R(*r) @ T(-piv)
            return done[n]

        return {n: get(n) for n in self.pieces}

    def apply(self, objs, mats, scale=1.0, at=(0, 0, 0)):
        M = np.array(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)), float)
        for n, ob in objs.items():
            piv = V(*self.pieces[n]["pivot"])
            d = T(at) @ np.diag((scale, scale, scale, 1)) @ mats[n] @ T(piv)
            ob.matrix_world = Matrix((M @ d @ M.T).tolist())

    def blink(self, c):
        """Spostamento delle palpebre: 0 nascoste, 1 chiuse."""
        return tuple(self.lid * c)


def wings(pose, up, sweep=0.0, up_r=None):
    pose["alaD"] = ((0, 0, 0), (0, sweep, up))
    pose["alaS"] = ((0, 0, 0), (0, -sweep, -(up if up_r is None else up_r)))


def idle(rig, f, n=90):
    b = wave(f, 45)
    tilt = keys(f, (0, 0), (22, 0), (36, 14), (60, 14), (76, 0), (90, 0))
    closed = max(keys(f, (10, 0), (12, 1), (14, 1), (16, 0)), keys(f, (64, 0), (66, 1), (68, 0), (70, 1), (72, 0)))
    pose = {
        "corpo": ((0, 0.028 * b, 0), (1.2 * b, 0, 0)),
        "testa": ((0, 0.035 * wave(f, 45, 0.12), 0), (-1.5 * wave(f, 45, 0.15) - tilt * 0.3, tilt * 0.5, tilt)),
        "palpebre": (rig.blink(closed), (0, 0, 0)),
        "coda": ((0, 0, 0), (3 * wave(f, 90, 0.25), 9 * wave(f, 45, 0.2), 0)),
    }
    wings(pose, 6 * wave(f, 45, 0.18), 3 * wave(f, 90))
    return pose


def hop(rig, f, n=30):
    """Saltello pesante con un colpo d'ala: accucciata, stacco, volo ad arco, atterraggio schiacciato."""
    u = f % n
    high = keys(u, (0, 0), (5, 0), (8, 0.35), (13, 0.72), (18, 0.45), (21, 0), (n, 0))
    squat = keys(u, (0, 0), (5, -0.14), (8, 0.05), (13, 0), (20, 0.02), (22, -0.19), (25, 0.03), (n, 0))
    lag = keys(u, (0, 0), (6, -0.05), (10, -0.08), (15, 0.04), (21, 0.06), (23, -0.1), (26, 0.04), (n, 0))
    lean = keys(u, (0, 0), (5, 8), (10, -9), (16, 2), (21, 7), (23, 6), (n, 0))
    flap = keys(u, (0, 0), (5, 30), (10, -24), (15, 22), (20, 34), (23, -16), (26, 8), (n, 0))
    tail = keys(u, (0, 0), (6, 10), (11, -16), (16, -4), (21, 16), (25, -9), (n, 0))
    air = keys(u, (5, 0), (10, 1), (18, 0.4), (21, 0))
    pose = {
        "root": ((0, high, 0), (0, 0, 0)),
        "corpo": ((0, squat, 0), (lean * 0.6, 0, 0)),
        "testa": ((0, lag, 0), (keys(u, (0, 0), (5, 6), (11, -9), (18, 2), (22, 11), (26, -3), (n, 0)), 0, 0)),
        "palpebre": (rig.blink(keys(u, (20, 0), (22, 1), (24, 1), (26, 0))), (0, 0, 0)),
        "coda": ((0, 0, 0), (tail, 6 * wave(u, n), 0)),
    }
    for name, side in (("zampaS", -1), ("zampaD", 1)):
        pose[name] = ((side * -squat * 0.25, 0.1 * air, -0.04 * air), (24 * air, 0, side * 6 * air))
    wings(pose, flap, 6 * air)
    return pose


def fly(rig, f, n=30):
    beat = wave(f, n / 2)
    pose = {
        "root": ((0, 0.9 - 0.13 * wave(f, n / 2, 0.08), 0), (17 + 3 * wave(f, n, 0.2), 0, 4 * wave(f, n))),
        "corpo": ((0, 0, 0), (2 * wave(f, n / 2, 0.2), 0, 0)),
        "testa": ((0, 0.04 * wave(f, n / 2, 0.3), 0), (-17 - 3 * wave(f, n / 2, 0.25), 0, -2 * wave(f, n, 0.15))),
        "coda": ((0, 0, 0), (-8 + 13 * wave(f, n / 2, 0.3), 11 * wave(f, n, 0.25), 0)),
        "zampaS": ((0, 0.04 * wave(f, n / 2, 0.3), 0), (36 + 9 * wave(f, n / 2, 0.35), 0, -7)),
        "zampaD": ((0, 0.04 * wave(f, n / 2, 0.4), 0), (36 + 9 * wave(f, n / 2, 0.45), 0, 7)),
    }
    wings(pose, 8 + 36 * beat, 10 * wave(f, n / 2, 0.25))
    return pose


def happy(rig, f, n=66):
    high = keys(f, (8, 0), (12, 0.6), (22, 1.45), (30, 1.45), (40, 0), (44, 0), (50, 0.3), (56, 0))
    squat = keys(f, (0, 0), (8, -0.2), (12, 0.08), (18, 0), (39, 0.02), (42, -0.23), (47, 0.04), (56, -0.07), (62, 0.01), (n, 0))
    spin = keys(f, (12, 0), (36, 360))
    eyes = keys(f, (12, 0), (14, 1), (48, 1), (51, 0))
    up = keys(f, (0, 0), (8, -18), (13, 34), (18, 12), (23, 34), (28, 12), (33, 36), (39, 30), (43, -22), (49, 12), (56, -6), (n, 0))
    air = keys(f, (8, 0), (14, 1), (34, 1), (40, 0))
    pose = {
        "root": ((0, high, 0), (0, 0 if f >= 36 else spin, 0)),
        "corpo": ((0, squat, 0), (keys(f, (0, 0), (8, 10), (14, -9), (36, -5), (42, 10), (48, -3), (56, 0)), 0, 0)),
        "testa": (
            (0, keys(f, (8, 0), (14, -0.07), (24, 0.05), (39, 0.06), (43, -0.13), (48, 0.05), (56, 0)), 0),
            (keys(f, (0, 0), (8, 9), (16, -13), (36, -9), (43, 13), (49, -5), (58, 0)), 0, keys(f, (40, 0), (50, -8), (58, 0))),
        ),
        "palpebre": (rig.blink(eyes), (0, 0, 0)),
        "coda": ((0, 0, 0), (keys(f, (0, 0), (8, 12), (15, -20), (30, 6), (40, 22), (45, -14), (51, 9), (58, 0)), 20 * wave(f, 22) * air, 0)),
    }
    for name, side in (("zampaS", -1), ("zampaD", 1)):
        pose[name] = ((side * (0.05 * air - squat * 0.2), 0.1 * air, 0), (-16 * air, 0, side * 14 * air))
    wings(pose, up, -8 * air)
    return pose


ANIMS = {"idle": (idle, 90), "saltello": (hop, 30), "volo": (fly, 30), "felice": (happy, 66)}


def export_json(rig, path):
    """Per pezzo e fotogramma [x, y, z, rx, ry, rz]: pezzo.CFrame = CFrame.new(x,y,z) * fromEulerAnglesXYZ(rx,ry,rz) * riposo."""
    out = {"fps": FPS, "angoli": "gradi, CFrame.fromEulerAnglesXYZ", "anims": {}}
    for name, (fn, n) in ANIMS.items():
        tracks = {p: [] for p in rig.pieces}
        for f in range(n):
            for p, m in rig.matrices(fn(rig, f, n)).items():
                tracks[p].append([round(float(x), 3) for x in (*m[:3, 3], *euler(m))])
        # i cicli si chiudono, "felice" torna al riposo: nessuno scatto
        first, last = rig.matrices(fn(rig, 0, n)), rig.matrices(fn(rig, n if name != "felice" else n - 1, n))
        assert all(np.abs(first[p] - last[p]).max() < 0.03 for p in first), f"{name}: il ciclo non si chiude"
        out["anims"][name] = {"frames": n, "loop": name != "felice", "pieces": tracks}
    Path(path).write_text(json.dumps(out, separators=(",", ":")))


def export_glb(objs, path, atlas):
    m = bpy.data.materials.new("atlante")
    m.use_nodes, m.use_backface_culling = True, True  # DoubleSided spento: il contorno e' un guscio rovesciato
    tex = m.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(str(atlas))
    m.node_tree.links.new(tex.outputs["Color"], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
    for o in objs.values():
        o.data.materials[0] = m
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs.values():
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(path), use_selection=True, export_format="GLB", export_extras=True)
