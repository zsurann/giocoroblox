"""Mesh esatte e cottura dei pezzi dell'Owner (copia di art/scoperta/motore.py). Coordinate Roblox (X destra, Y su, +Z camera), in stud.
Riusa art/pets (colori, smart_project) e art/pets-build.py (GLB)."""

import importlib.util
import io
import math
import sys
from pathlib import Path

import numpy as np
import bpy  # noqa: F401  (porta mathutils)
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import tessellate_polygon
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "pets"))
from lib import V, mix, rgb, soft, unwrap, link  # noqa: E402

spec = importlib.util.spec_from_file_location("pets_build", HERE.parent / "pets-build.py")
pets = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pets)

OUT = HERE / "out"
INK = V(34, 16, 58) / 255
KEY = V(-0.45, 0.65, 0.6) / np.linalg.norm((-0.45, 0.65, 0.6))


# ---------- forme: tutte danno (vertici, triangoli) ----------
def rot(axis, deg):
    a, c, s = "xyz".index(axis), math.cos(math.radians(deg)), math.sin(math.radians(deg))
    m, i, j = np.eye(3), (a + 1) % 3, (a + 2) % 3
    m[i, i], m[i, j], m[j, i], m[j, j] = c, -s, s, c
    return m


def move(mesh, at=(0, 0, 0), r=None, scale=1):
    v, f = mesh
    v = v * scale
    if r is not None:
        v = v @ r.T
    return v + at, f


def join(*meshes):
    n, vs, fs = 0, [], []
    for v, f in meshes:
        vs.append(v)
        fs.append(f + n)
        n += len(v)
    return np.concatenate(vs), np.concatenate(fs)


def outward(mesh):
    """Triangoli girati verso fuori (volume positivo)."""
    v, f = mesh
    t = v[f]
    return (v, f) if np.einsum("ij,ij->i", t[:, 0], np.cross(t[:, 1], t[:, 2])).sum() >= 0 else (v, f[:, ::-1])


def grid(rows, close=True):
    """Pelle fra anelli di uguale lunghezza."""
    v = np.concatenate(rows)
    m, f = len(rows[0]), []
    for i in range(len(rows) - 1):
        for j in range(m if close else m - 1):
            a, b, c, d = i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j
            f += [(a, b, c), (a, c, d)]
    f = np.array(f)
    t = v[f]
    f = f[np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1) > 1e-7]
    used = np.unique(f)
    return v[used], np.searchsorted(used, f)


def lathe(profile, seg=24, wave=None, turn=0.0):
    """profile [(r, y)] attorno a Y. wave(angolo, r, y) sposta y."""
    t = np.arange(seg) * 2 * math.pi / seg + turn
    rows = []
    for r, y in profile:
        ys = np.full(seg, float(y)) if wave is None else y + wave(t, r, y)
        rows.append(np.stack((r * np.sin(t), ys, r * np.cos(t)), 1))
    return outward(grid(rows))


def ball(r, at=(0, 0, 0), seg=12, rings=8, scale=(1, 1, 1)):
    a = np.linspace(-math.pi / 2, math.pi / 2, rings)
    v, f = lathe([(r * math.cos(x), r * math.sin(x)) for x in a], seg)
    return v * scale + at, f


def torus(R, r, seg=32, sides=8, squash=1.0, arc=(0, 360)):
    full = arc == (0, 360)
    ts = np.radians(np.linspace(*arc, seg + 1)[: seg if full else seg + 1])
    a = np.arange(sides) * 2 * math.pi / sides
    rows = [
        np.stack(((R + r * np.cos(a)) * math.sin(t), r * squash * np.sin(a), (R + r * np.cos(a)) * math.cos(t)), 1)
        for t in ts
    ]
    if full:
        rows.append(rows[0])
    else:  # tappi: l'anello si chiude in punta
        rows = [np.tile(rows[0].mean(0), (sides, 1))] + rows + [np.tile(rows[-1].mean(0), (sides, 1))]
    return outward(grid(rows))


def tube(path, radii, sides=8):
    path, radii = np.asarray(path, float), np.asarray(radii, float)
    d = np.gradient(path, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    side = np.cross(d[0], (0, 0, 1) if abs(d[0, 2]) < 0.9 else (0, 1, 0))
    a = np.arange(sides) * 2 * math.pi / sides
    rows = [np.tile(path[0], (sides, 1))]
    for p, t, r in zip(path, d, radii):
        side = side - t * (side @ t)
        side /= np.linalg.norm(side)
        rows.append(p + r * (np.cos(a)[:, None] * side + np.sin(a)[:, None] * np.cross(t, side)))
    rows.append(np.tile(path[-1] + d[-1] * radii[-1], (sides, 1)))
    return outward(grid(rows))


def inward(loop):
    """Normale 2D verso l'interno della materia: i contorni hanno la materia a sinistra."""
    e = np.roll(loop, -1, 0) - loop
    e /= np.maximum(np.linalg.norm(e, axis=1), 1e-9)[:, None]
    n = np.stack((-e[:, 1], e[:, 0]), 1)
    m = n + np.roll(n, 1, 0)
    m /= np.maximum(np.linalg.norm(m, axis=1), 1e-9)[:, None]
    return m / np.maximum((m * n).sum(1), 0.5)[:, None]


def area(loop):
    return 0.5 * np.sum(loop[:, 0] * np.roll(loop[:, 1], -1) - np.roll(loop[:, 0], -1) * loop[:, 1])


def extrude(loops, depth, bevel=0.05, back=True):
    """Sagome 2D (la prima fuori, le altre buchi) estruse lungo Z, spigoli smussati."""
    loops = [np.asarray(l, float) for l in loops]
    loops = [l if (area(l) > 0) == (i == 0) else l[::-1] for i, l in enumerate(loops)]
    h, b = depth / 2, min(bevel, depth / 2)
    levels = [(1.0, h), (0.0, h - b)] + ([(0.0, b - h), (1.0, -h)] if back else [(0.0, -h)])  # uno smusso solo
    parts, caps = [], [[], []]
    for loop in loops:
        n = inward(loop)
        parts.append(grid([np.column_stack((loop + n * b * s, np.full(len(loop), z))) for s, z in levels]))
        caps[0].append(loop + n * b)
        caps[1].append(loop + n * b * levels[-1][0])
    for which, z in ((0, h), (1, -h)):
        pts = np.concatenate(caps[which])
        tri = np.array(tessellate_polygon([[Vector((x, y, 0)) for x, y in l] for l in caps[which]]))
        t = pts[tri]
        e1, e2 = t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]
        ccw = e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0] > 0
        want = ccw if which == 0 else ~ccw
        tri[~want] = tri[~want][:, ::-1]
        parts.append((np.column_stack((pts, np.full(len(pts), z))), tri))
    v, f = join(*parts)
    # i fianchi: la prima striscia dice da che parte guardano
    side = sum(len(p[1]) for p in parts[: len(loops)])
    t = v[f[:side]]
    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
    out2d = -np.concatenate([np.tile(inward(l), (1, 1)) for l in loops])
    base = np.concatenate(loops)
    mid = t.mean(1)[:, :2]
    near = np.argmin(((mid[:, None] - base[None]) ** 2).sum(2), 1)
    flat = np.hypot(n[:, 0], n[:, 1]) > np.abs(n[:, 2]) * 0.5  # conta anche gli smussi: nei pezzi sottili non c'e' altro
    if ((n[flat, :2] * out2d[near[flat]]).sum(1) > 0).mean() < 0.5:
        f[:side] = f[:side, ::-1]
    return v, f


def ngon(n, r, inner=None, turn=90, c=(0, 0)):
    k = n * (2 if inner else 1)
    a = np.radians(turn) + np.arange(k) * 2 * math.pi / k
    rr = np.where(np.arange(k) % 2 == 1, inner if inner else r, r)
    return np.stack((c[0] + rr * np.cos(a), c[1] + rr * np.sin(a)), 1)


# ---------- pezzi ----------
class Part:
    """Un volume di un pezzo: mesh, colore(P, N), lucido, contorno. hull(centro, normale) sceglie le facce contornate."""

    own_uv, front, both = None, False, False  # both: illuminato uguale davanti e dietro (l'ala sinistra e' la destra girata)

    def __init__(self, mesh, paint, line=0.055, gloss=0.6, crease=50, glow=0.0, uv=1.0, hull=None):
        self.V, self.F = np.asarray(mesh[0], float), np.asarray(mesh[1])
        self.paint, self.line, self.gloss, self.glow, self.uv, self.hull = paint, line, gloss, glow, uv, hull
        self.V, self.F, self.N = split(self.V, self.F, crease)


def face_normals(v, f):
    t = v[f]
    return np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])


def unit(a):
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-12)


def split(v, f, crease):
    """Salda i vertici coincidenti e li ridivide agli spigoli: normali morbide dove serve, nette altrove."""
    _, weld = np.unique(np.round(v, 4), axis=0, return_inverse=True)
    w = weld[f]
    fn = face_normals(v, f)
    fu = unit(fn)
    touch = [[] for _ in range(w.max() + 1)]
    for i, tri in enumerate(w):
        for k in tri:
            touch[k].append(i)
    verts, normals, faces, seen = [], [], np.zeros_like(f), {}
    for i, tri in enumerate(f):
        for c, p in enumerate(tri):
            near = [j for j in touch[w[i, c]] if fu[j] @ fu[i] > math.cos(math.radians(crease))] or [i]
            key = (w[i, c], tuple(near))
            if key not in seen:
                seen[key] = len(verts)
                verts.append(v[p])
                normals.append(fn[near].sum(0))
            faces[i, c] = seen[key]
    return np.array(verts), faces, unit(np.array(normals))


def occlusion(parts):
    """Ombra di contatto per vertice, coi raggi: quella che fa leggere i pezzi sovrapposti."""
    v, f = join(*[(p.V, p.F) for p in parts])
    tree = BVHTree.FromPolygons(v.tolist(), f.tolist())
    rng = np.random.default_rng(3)
    dirs = unit(rng.normal(size=(40, 3)))
    for p in parts:
        ao = np.zeros(len(p.V))
        for i, (q, n) in enumerate(zip(p.V, p.N)):
            d = dirs * np.where(dirs @ n < 0, -1, 1)[:, None]
            start = Vector(q + n * 0.03)
            ao[i] = sum(1 - h[3] / 0.9 for h in (tree.ray_cast(start, Vector(x), 0.9) for x in d) if h[0]) / len(d)
        p.ao = ao


def shade(col, P, N, ao, gloss, glow):
    """La luce cotta: cartoon lucido, ombra viola, riflesso netto, bordo di luce."""
    light = np.clip(N @ KEY * 0.5 + 0.5, 0, 1)[:, None]
    tone = mix(V(0.50, 0.36, 0.72), V(1.05, 1.02, 1.0), soft(-0.12, -light[:, 0], 0.55) * 0.45 + light[:, 0] * 0.55)
    out = col * tone
    out = out * (1 - np.clip(ao * 0.8, 0, 0.35)[:, None] * (1 - V(0.45, 0.25, 0.65)))
    half = unit(KEY + V(0, 0, 1))
    spec = np.clip(N @ half, 0, 1)
    out = mix(out, V(1, 0.98, 0.92), gloss * (soft(-0.984, -spec, 0.012) * 0.7 + spec**16 * 0.16))
    rim = np.clip(1 - np.abs(N[:, 2]), 0, 1) ** 3 * np.clip(N[:, 0] * 0.6 - N[:, 1] * 0.5 + 0.3, 0, 1)
    out = out + (col * 0.5 + 0.3) * (rim * gloss * 0.7)[:, None]
    return np.clip(mix(out, col, glow), 0, 1)


def raster(parts, size):
    """Per ogni pixel coperto: quale volume, punto, normale, ombra."""
    who = np.full((size, size), -1)
    best = np.full((size, size), -1e9)
    data = np.zeros((size, size, 7))
    for i, p in enumerate(parts):
        attr = np.column_stack((p.V, p.N, p.ao))
        for f, uv in zip(p.F, p.UV):
            t = uv * size - 0.5
            lo = np.maximum(np.floor(t.min(0)).astype(int) - 1, 0)
            hi = np.minimum(np.ceil(t.max(0)).astype(int) + 2, size)
            x, y = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
            e1, e2 = t[1] - t[0], t[2] - t[0]
            det = e1[0] * e2[1] - e1[1] * e2[0]
            if abs(det) < 1e-9:
                continue
            dx, dy = x - t[0, 0], y - t[0, 1]
            w1, w2 = (dx * e2[1] - dy * e2[0]) / det, (e1[0] * dy - e1[1] * dx) / det
            w = np.stack((1 - w1 - w2, w1, w2), -1)
            score = w.min(-1)
            m = (score > -0.6) & (score > best[y, x])
            xx, yy = x[m], y[m]
            best[yy, xx] = np.minimum(score[m], 0)
            who[yy, xx] = i
            data[yy, xx] = np.clip(w[m], -0.1, 1.1) @ attr[f]
    return who, data


def bake(pieces, size=1024):
    """pieces {nome: [Part]} -> {nome: (pos, normali, uv per GLB, indici)}, PNG."""
    parts = [p for ps in pieces.values() for p in ps]
    for p in parts:
        p.ob = link("p", p.V, p.F)
        p.b = None
    occlusion(parts)
    unwrap(parts)
    who, data = raster(parts, size)
    img = np.zeros((size, size, 3))
    for i, p in enumerate(parts):
        m = who == i
        P, N, ao = data[m, :3], unit(data[m, 3:6]), data[m, 6]
        lit = np.column_stack((N[:, :2], np.abs(N[:, 2]))) if p.both else N
        img[m] = shade(p.paint(P, N), P, lit, ao, p.gloss, p.glow)
    filled = who >= 0
    for _ in range(6):  # margine oltre le cuciture
        acc, num = np.zeros_like(img), np.zeros((size, size))
        for s, a in ((1, 0), (-1, 0), (1, 1), (-1, 1)):
            f = np.roll(filled, s, a)
            acc += np.roll(img, s, a) * f[..., None]
            num += f
        grow = ~filled & (num > 0)
        img[grow] = acc[grow] / num[grow, None]
        filled |= grow
    img[~filled] = INK
    img[-14:, -14:] = INK
    png = io.BytesIO()
    Image.fromarray((img[::-1] * 255).astype(np.uint8)).save(png, "PNG")

    ink = V(1 - 7 / size, 7 / size)
    meshes = {}
    for name, ps in pieces.items():
        pos, nor, uv, idx, n = [], [], [], [], 0
        for p in ps:
            # un vertice per angolo di triangolo dove le UV si aprono
            key = np.column_stack((p.F.ravel(), np.round(p.UV.reshape(-1, 2), 5)))
            u, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
            src = p.F.ravel()[first]
            pos.append(p.V[src])
            nor.append(p.N[src])
            tuv = p.UV.reshape(-1, 2)[first]
            uv.append(np.column_stack((tuv[:, 0], 1 - tuv[:, 1])))
            idx.append(inv.ravel() + n)
            n += len(src)
            if p.line:  # contorno: guscio gonfiato e rovesciato
                _, weld = np.unique(np.round(p.V, 4), axis=0, return_inverse=True)
                sm = np.zeros((weld.max() + 1, 3))
                for k in range(3):
                    np.add.at(sm, weld[p.F[:, k]], face_normals(p.V, p.F))
                sm = unit(sm)[weld]
                f = p.F
                if p.hull:
                    f = f[p.hull(p.V[f].mean(1), unit(face_normals(p.V, f)))]
                used = np.unique(f)
                pos.append(p.V[used] + sm[used] * p.line)
                nor.append(-sm[used])
                uv.append(np.tile((ink[0], 1 - ink[1]), (len(used), 1)))
                idx.append(np.searchsorted(used, f[:, ::-1]).ravel() + n)
                n += len(used)
        meshes[name] = (np.concatenate(pos), np.concatenate(nor), np.concatenate(uv), np.concatenate(idx))
    return meshes, png.getvalue()


def save(group, meshes, png):
    OUT.mkdir(exist_ok=True)
    pets.write_glb(OUT / f"{group}.glb", [(n, m, 0) for n, m in meshes.items()], [(png, {"alphaMode": "OPAQUE"})])
    tris = {n: len(m[3]) // 3 for n, m in meshes.items()}
    print(group, tris, "totale", sum(tris.values()), flush=True)
