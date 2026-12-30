"""Base comune: modelli del gioco (GLB) resi in Cycles con contorno scuro, e pennelli PIL.
GLB: `node art/ui/export.mjs <cartella>` e poi UI_GLB=<cartella>."""
import bpy, math, os, random, tempfile
from mathutils import Vector
from PIL import Image, ImageDraw, ImageFilter, ImageChops

GLB = os.environ.get('UI_GLB', '/tmp/ui-glb') + '/'
WORK = os.environ.get('UI_WORK', tempfile.gettempdir()) + '/'
INK = (28, 12, 56)

def lin(h):
    return tuple(((int(h[i:i+2], 16) / 255) ** 2.2) for i in (0, 2, 4)) + (1,)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = 'CYCLES'
    s.cycles.samples = 24
    s.cycles.use_denoising = True
    s.cycles.transparent_max_bounces = 64
    s.render.threads_mode, s.render.threads = 'FIXED', 2
    s.render.film_transparent = True
    s.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True
    bg = w.node_tree.nodes['Background']
    bg.inputs[0].default_value = (0.55, 0.5, 0.75, 1); bg.inputs[1].default_value = 0.75

def mat(name, color, glow=0.0, metal=0.0, rough=0.45):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = color
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    b.inputs['Emission Color'].default_value = color
    b.inputs['Emission Strength'].default_value = glow
    return m

def ink_mat():
    """Guscio rovesciato: si vede solo la faccia lontana, quindi resta il bordo."""
    m = bpy.data.materials.get('ink')
    if m: return m
    m = bpy.data.materials.new('ink'); m.use_nodes = True
    t = m.node_tree; t.nodes.clear()
    out = t.nodes.new('ShaderNodeOutputMaterial'); mix = t.nodes.new('ShaderNodeMixShader')
    geo = t.nodes.new('ShaderNodeNewGeometry'); tr = t.nodes.new('ShaderNodeBsdfTransparent'); em = t.nodes.new('ShaderNodeEmission')
    em.inputs[0].default_value = lin('%02X%02X%02X' % INK)
    t.links.new(geo.outputs['Backfacing'], mix.inputs[0])
    t.links.new(em.outputs[0], mix.inputs[1]); t.links.new(tr.outputs[0], mix.inputs[2])
    t.links.new(mix.outputs[0], out.inputs[0])
    return m

def shell(o, width):
    """Contorno di un oggetto mesh, largo `width` in unità di scena."""
    d = o.copy(); d.data = o.data.copy(); bpy.context.collection.objects.link(d)
    d.parent = o.parent; d.matrix_world = o.matrix_world.copy()
    bpy.context.view_layer.update()
    scale = d.matrix_world.to_scale().x or 1
    import bmesh
    bm = bmesh.new(); bm.from_mesh(d.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bm.normal_update()
    moves = [v.normal * (width / scale) for v in bm.verts]
    for v, n in zip(bm.verts, moves): v.co += n
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(d.data); bm.free()
    d.data.materials.clear(); d.data.materials.append(ink_mat())
    d.visible_shadow = d.visible_diffuse = d.visible_glossy = False
    return d

def model(key, size=None, loc=(0, 0, 0), rot=(0, 0, 0), ink=0.012, tints=None):
    """Carica un modello del gioco: alto `size` (lato massimo), piedi in `loc`, rot in gradi."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=GLB + key + '.glb')
    objs = [o for o in bpy.data.objects if o not in before and o.type == 'MESH']
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    lo = Vector(map(min, zip(*pts))); hi = Vector(map(max, zip(*pts)))
    k = (size / max(hi - lo)) if size else 1
    root = bpy.data.objects.new(key, None); bpy.context.collection.objects.link(root)
    for o in objs:
        w = o.matrix_world.copy(); o.parent = None; o.matrix_world = w
        kind, hexa = o.name.split(':')[0], o.name.split(':')[1][:6]
        hexa = (tints or {}).get(hexa, hexa)
        o.data.materials.clear()
        neon, metal, glass = kind == 'Neon', kind == 'Metal', kind == 'Glass'
        m = mat(kind + hexa, lin(hexa), 0.9 if neon else 0.04, 0.55 if metal else 0, 0.25 if metal or glass else 0.45)
        if glass: m.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = 0.55
        o.data.materials.append(m)
        for p in o.data.polygons: p.use_smooth = True
    off = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, lo.z))
    for o in objs:
        w = o.matrix_world.copy(); w.translation -= off; o.parent = root; o.matrix_world = w
    root.scale = (k, k, k); root.location = loc; root.rotation_euler = [math.radians(a) for a in rot]
    bpy.context.view_layer.update()
    if ink:
        for o in objs:
            if not o.name.startswith(('Glass', 'Neon')): shell(o, ink)
    return root

def light(dirv, color, strength):
    l = bpy.data.lights.new('s', 'SUN'); l.energy = strength; l.color = lin(color)[:3]; l.angle = 0.2
    o = bpy.data.objects.new('s', l); bpy.context.collection.objects.link(o)
    o.rotation_euler = Vector(dirv).to_track_quat('Z', 'Y').to_euler()

def studio(rim='FF55D0', rim2='35E6FF'):
    light((-0.6, -0.8, 0.7), 'FFF0D0', 2.6)   # chiave calda da davanti a sinistra
    light((1, 0.6, 0.3), rim, 3.5)            # controluce colorati
    light((-1, 0.7, 0.2), rim2, 3.0)

def camera(target, dist, elev=8, azim=0, lens=70):
    c = bpy.data.cameras.new('c'); c.lens = lens
    o = bpy.data.objects.new('c', c); bpy.context.collection.objects.link(o)
    e, a = math.radians(elev), math.radians(azim)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    o.location = Vector(target) + d * dist
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    bpy.context.scene.camera = o

def render(w, h, name='r'):
    s = bpy.context.scene
    s.render.resolution_x, s.render.resolution_y = w, h
    s.render.image_settings.file_format, s.render.image_settings.color_mode = 'PNG', 'RGBA'
    s.render.filepath = WORK + name + '.png'
    bpy.ops.render.render(write_still=True)
    return Image.open(s.render.filepath).convert('RGBA')

# ---------- pennelli PIL ----------
def rgb(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def gradient(w, h, stops):
    col = Image.new('RGB', (1, h))
    for y in range(h):
        t = y / max(h - 1, 1)
        for (a, ca), (b, cb) in zip(stops, stops[1:]):
            if a <= t <= b:
                k = (t - a) / (b - a or 1)
                col.putpixel((0, y), tuple(round(x + (z - x) * k) for x, z in zip(rgb(ca), rgb(cb)))); break
    return col.resize((w, h)).convert('RGBA')

def glow(img, x, y, r, color, alpha=255, squash=1.0):
    """Alone morbido in (x, y)."""
    g = Image.radial_gradient('L').point(lambda v: round(max(0, 1 - v / 128) ** 1.6 * alpha))
    g = g.resize((round(r * 2), round(r * 2 * squash)))
    a = Image.new('L', img.size, 0); a.paste(g, (round(x - r), round(y - r * squash)))
    layer = Image.new('RGBA', img.size, rgb(color) + (0,)); layer.putalpha(a)
    img.alpha_composite(layer)

def rays(img, x, y, n, color, alpha, turn=0.0, r=None):
    r = r or max(img.size) * 1.5
    a = Image.new('L', (img.width * 2, img.height * 2), 0); d = ImageDraw.Draw(a)
    for i in range(n):
        t = turn + i * 2 * math.pi / n; u = t + math.pi / n * 0.9
        d.polygon([(2*x, 2*y), (2*x + 2*r*math.cos(t), 2*y + 2*r*math.sin(t)), (2*x + 2*r*math.cos(u), 2*y + 2*r*math.sin(u))], fill=alpha)
    a = a.resize(img.size, Image.LANCZOS)
    fade = Image.new('L', img.size, 0)
    fade.paste(Image.radial_gradient('L').point(lambda v: min(255, max(0, (128 - v) * 5))).resize((round(r*2), round(r*2))), (round(x - r), round(y - r)))
    layer = Image.new('RGBA', img.size, rgb(color) + (0,)); layer.putalpha(ImageChops.multiply(a, fade))
    img.alpha_composite(layer)

def outline(layer, width, color=INK):
    """Bordo scuro attorno alla sagoma (margine compreso)."""
    a = layer.getchannel('A')
    big = a.filter(ImageFilter.GaussianBlur(width * 0.6)).point(lambda v: min(255, max(0, (v - 12) * 14)))
    big = ImageChops.lighter(big.filter(ImageFilter.GaussianBlur(0.7)), a)
    out = Image.new('RGBA', layer.size, color + (0,)); out.putalpha(big)
    out.alpha_composite(layer)
    return out

def halo(img, layer, color, radius, gain=1.6):
    """Luce colorata dietro una sagoma."""
    a = layer.getchannel('A').filter(ImageFilter.GaussianBlur(radius)).point(lambda v: min(255, round(v * gain)))
    g = Image.new('RGBA', img.size, rgb(color) + (0,)); g.putalpha(a); img.alpha_composite(g)

def hourglass(d, x, y, s, angle, fill, edge=None):
    """Clessidra piccola: la sabbia del tempo del gioco."""
    c, n = math.cos(angle), math.sin(angle)
    P = lambda px, py: (x + (px*c - py*n)*s, y + (px*n + py*c)*s)
    shape = [P(-.55, -.8), P(.55, -.8), P(.55, -.62), P(.12, 0), P(.55, .62), P(.55, .8), P(-.55, .8), P(-.55, .62), P(-.12, 0), P(-.55, -.62)]
    d.polygon(shape, fill=fill, outline=edge, width=max(1, round(s * .14)) if edge else 1)

def star(d, x, y, r, fill):
    pts = []
    for i in range(8):
        k = r if i % 2 == 0 else r * .22; t = i * math.pi / 4 - math.pi / 2
        pts.append((x + k*math.cos(t), y + k*math.sin(t)))
    d.polygon(pts, fill=fill)

def particles(img, n, seed, box=None, sizes=(2, 7), colors=('FFF6C0', 'FFD23F', 'FFFFFF', '7FF4FF'), glasses=0):
    """Granelli, scintille e clessidre, disegnati al doppio e ridotti."""
    rnd = random.Random(seed); W, H = img.size
    x0, y0, x1, y1 = box or (0, 0, W, H)
    l = Image.new('RGBA', (W*2, H*2), (255, 240, 180, 0)); d = ImageDraw.Draw(l)
    for i in range(n):
        x, y = rnd.uniform(x0, x1)*2, rnd.uniform(y0, y1)*2; s = rnd.uniform(*sizes)*2
        c = rgb(rnd.choice(colors)) + (255,)
        if i % 5 == 0: star(d, x, y, s*2.2, c)
        else: d.ellipse([x-s/2, y-s/2, x+s/2, y+s/2], fill=c)
    for i in range(glasses):
        x, y = rnd.uniform(x0, x1)*2, rnd.uniform(y0, y1)*2; s = rnd.uniform(9, 16)*2
        hourglass(d, x, y, s, rnd.uniform(-.8, .8), rgb('FFD23F') + (255,), INK + (255,))
    img.alpha_composite(l.resize((W, H), Image.LANCZOS))

def sandstream(img, pts, width, seed, colors=('FFB21F', 'FFD23F', 'FFF0A0')):
    """Nastro di sabbia: granelli lungo una curva di Bézier cubica, denso al centro."""
    rnd = random.Random(seed); W, H = img.size
    l = Image.new('RGBA', (W*2, H*2), (255, 200, 60, 0)); d = ImageDraw.Draw(l)
    def at(t): return [sum(math.comb(3, i) * (1-t)**(3-i) * t**i * pts[i][k] for i in range(4)) for k in (0, 1)]
    for i in range(2600):
        t = rnd.random(); x, y = at(t); sp = width * math.sin(math.pi * t) ** .5
        x += rnd.gauss(0, sp * .34); y += rnd.gauss(0, sp * .34); s = rnd.uniform(1.2, 4.2)
        d.ellipse([2*(x-s), 2*(y-s), 2*(x+s), 2*(y+s)], fill=rgb(rnd.choice(colors)) + (255,))
    l = l.resize((W, H), Image.LANCZOS)
    halo(img, l, 'FF9A1F', width * .25, 1.1)
    img.alpha_composite(l)

def clean(img):
    """Niente colore sporco nei pixel trasparenti: il colore dei bordi si spande sotto l'alfa 0."""
    import numpy as np
    a = np.array(img.convert('RGBA')).astype(np.float32)
    al = a[..., 3]; al[al < 6] = 0
    col = a[..., :3].copy(); have = al > 40
    col[~have] = 0
    for _ in range(24):
        acc = np.zeros_like(col); cnt = np.zeros(al.shape, np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            h = np.roll(have, (dy, dx), (0, 1)); acc += np.roll(col, (dy, dx), (0, 1)) * h[..., None]; cnt += h
        new = ~have & (cnt > 0)
        col[new] = acc[new] / cnt[new][..., None]; have = have | new
    if have.any(): col[~have] = col[have].mean(0)
    keep = al > 200
    col[keep] = a[..., :3][keep]
    return Image.fromarray(np.dstack([col, al]).round().astype(np.uint8), 'RGBA')

def tube(points, radius, color, metal=0.5, ink=0.012, closed=False):
    """Corda o bordo: una curva che diventa mesh, col suo contorno."""
    c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '3D'; c.bevel_depth = radius; c.bevel_resolution = 3; c.use_fill_caps = True
    s = c.splines.new('POLY'); s.points.add(len(points) - 1)
    for p, v in zip(s.points, points): p.co = (*v, 1)
    s.use_cyclic_u = closed
    o = bpy.data.objects.new('c', c); bpy.context.collection.objects.link(o)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(o)
    o = bpy.data.objects.new('t', me); bpy.context.collection.objects.link(o)
    me.materials.clear(); me.materials.append(mat('tube' + color, lin(color), 0.12, metal, 0.28))
    for p in me.polygons: p.use_smooth = True
    if ink: shell(o, ink)
    return o

def net(center, rx, ry, depth, rope=0.022, strands=14, turn=1.9, sag=0.17, color='FFC21F'):
    """La rete d'oro: sacco morbido a maglie annodate, appeso a punti da cui l'orlo ricade a festoni."""
    cx, cy, cz = center
    def at(a, t):  # t = 0 orlo, 1 fondo
        hang = abs(math.sin((a - math.pi / 2) * strands / 4))  # 0 nei punti di presa
        k = math.cos(t * math.pi / 2 * 0.93) ** 0.55 * (1 - 0.07 * hang * (1 - t))
        return (cx + rx * k * math.cos(a), cy + ry * k * math.sin(a), cz - depth * math.sin(t * math.pi / 2) - sag * hang * (1 - t) ** 2)
    step = 2 * math.pi / strands
    for i in range(strands):
        for d in (1, -1):
            tube([at(i * step + d * turn * j / 30, j / 30) for j in range(31)], rope, color)
    def bead(p, r, hexa):
        bpy.ops.mesh.primitive_uv_sphere_add(location=p, radius=r, segments=16, ring_count=8)
        o = bpy.context.object; o.data.materials.append(mat('bead' + hexa, lin(hexa), 0.15, 0.3, 0.25)); bpy.ops.object.shade_smooth(); shell(o, 0.011)
    m = 1
    while m * math.pi / (strands * turn) < 0.97:  # nodi agli incroci
        for i in range(strands):
            bead(at(i * step + (m % 2) * step / 2, m * math.pi / (strands * turn)), rope * 1.9, 'FFD94A')
        m += 1
    tube([at(math.pi / 2 + i * 2 * math.pi / 144, 0) for i in range(144)], rope * 2.3, color, closed=True)
    tube([at(i * 2 * math.pi / 48, 1) for i in range(48)], rope * 1.6, color, closed=True)
    for i in range(strands // 2):
        bead(at(math.pi / 2 + i * 2 * step, 0), rope * 4.2, 'FF4D8D')
