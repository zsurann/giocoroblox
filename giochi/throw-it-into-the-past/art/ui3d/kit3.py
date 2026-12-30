"""Base unica dell'interfaccia 3D: giocattoli lucidi, spigoli morbidi, contorno scuro, luce da sinistra in alto.
Pezzi piatti (tasti, cornici) con flat_cam, icone con icon_cam. Uso: vedi lavoro/UI3D.md."""
import bpy, bmesh, math, os
from mathutils import Matrix, Vector
INK = "1C0C38"

def lin(h):
    def f(v): return v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4
    return tuple(f(int(h[i:i+2], 16) / 255) for i in (0, 2, 4)) + (1,)

def start(samples=48):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = 'CYCLES'; s.cycles.samples = samples; s.cycles.use_denoising = True
    s.render.threads_mode, s.render.threads = 'FIXED', int(os.environ.get('UI_THREADS', 2))
    s.cycles.transparent_max_bounces = 32
    s.render.film_transparent = True; s.view_settings.view_transform = 'Standard'
    s.render.image_settings.color_mode = 'RGBA'
    w = bpy.data.worlds.new('w'); s.world = w; w.use_nodes = True
    b = w.node_tree.nodes['Background']; b.inputs[0].default_value = (.72, .70, 1, 1); b.inputs[1].default_value = .55
    def area(loc, size, power, color):
        d = bpy.data.lights.new('a', 'AREA'); d.size = size; d.energy = power; d.color = color
        o = bpy.data.objects.new('a', d); o.location = loc
        o.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); s.collection.objects.link(o)
    # assi: X destra, Y in alto, Z verso chi guarda
    area((-3, 5, 6), 3, 520, (1, .97, .9))      # chiave calda
    area((5, 1, 4), 3, 120, (.75, .8, 1))        # riempimento freddo
    area((0, -5, 3), 3, 110, (1, .55, .9))       # rimbalzo rosa da sotto

def mat(color, rough=.22, metal=0., glow=0., alpha=1., coat=.6):
    """color esadecimale. Oro: GOLD(). Vetro: alpha < 1."""
    k = f"{color}{rough}{metal}{glow}{alpha}"
    m = bpy.data.materials.get(k)
    if m: return m
    m = bpy.data.materials.new(k); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF'].inputs
    b['Base Color'].default_value = lin(color); b['Roughness'].default_value = rough; b['Metallic'].default_value = metal
    b['Emission Color'].default_value = lin(color); b['Emission Strength'].default_value = glow
    b['Alpha'].default_value = alpha; b['Coat Weight'].default_value = coat; b['Coat Roughness'].default_value = .08
    return m

def GOLD(): return mat("FFB81E", .26, .35, .10)

def ink_mat():
    m = bpy.data.materials.get('ink')
    if m: return m
    m = bpy.data.materials.new('ink'); m.use_nodes = True; t = m.node_tree; t.nodes.clear()
    N = t.nodes.new; out, mix = N('ShaderNodeOutputMaterial'), N('ShaderNodeMixShader')
    geo, tr, em = N('ShaderNodeNewGeometry'), N('ShaderNodeBsdfTransparent'), N('ShaderNodeEmission')
    em.inputs[0].default_value = lin(INK); L = t.links.new
    L(geo.outputs['Backfacing'], mix.inputs[0]); L(em.outputs[0], mix.inputs[1]); L(tr.outputs[0], mix.inputs[2]); L(mix.outputs[0], out.inputs[0])
    return m

def link(mesh, m, loc=(0, 0, 0), rot=(0, 0, 0), smooth=True):
    o = bpy.data.objects.new('o', mesh); bpy.context.scene.collection.objects.link(o)
    o.location = loc; o.rotation_euler = [math.radians(a) for a in rot]
    if m: mesh.materials.append(m)
    for p in mesh.polygons: p.use_smooth = smooth
    return o

def apply(o):
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data = me
    for p in me.polygons: p.use_smooth = True
    return o

def poly(points, depth, m, bevel=.05, loc=(0, 0, 0), rot=(0, 0, 0), seg=5, holes=()):
    """Sagoma 2D (lista di (x, y)) estrusa di `depth` verso chi guarda, spigoli tondi. holes: altre sagome da bucare."""
    c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '2D'; c.fill_mode = 'BOTH'
    c.extrude = max(depth / 2 - bevel, .001); c.bevel_depth = bevel; c.bevel_resolution = seg; c.offset = -bevel
    for ring in (points, *holes):
        s = c.splines.new('POLY'); s.points.add(len(ring) - 1); s.use_cyclic_u = True
        for p, (x, y) in zip(s.points, ring): p.co = (x, y, 0, 1)
    t = bpy.data.objects.new('t', c); bpy.context.scene.collection.objects.link(t)
    dg = bpy.context.evaluated_depsgraph_get(); dg.update()
    me = bpy.data.meshes.new_from_object(t.evaluated_get(dg)); bpy.data.objects.remove(t)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); me.materials.clear()
    o = link(me, m, loc, rot)
    mod = o.modifiers.new('n', 'WEIGHTED_NORMAL'); mod.keep_sharp = False
    return apply(o)

def rrect(w, h, r, n=10, cx=0, cy=0):
    """Rettangolo tondo, per poly()."""
    pts = []
    for (sx, sy, a) in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        for i in range(n + 1):
            t = math.radians(a + 90 * i / n)
            pts.append((cx + sx * (w / 2 - r) + r * math.cos(t), cy + sy * (h / 2 - r) + r * math.sin(t)))
    return pts

def ngon(n, r, turn=90, inner=None, cx=0, cy=0):
    """Poligono regolare o, con `inner`, stella a n punte."""
    k = n * (2 if inner else 1)
    return [(cx + (inner if inner and i % 2 else r) * math.cos(math.radians(turn) + math.tau * i / k),
             cy + (inner if inner and i % 2 else r) * math.sin(math.radians(turn) + math.tau * i / k)) for i in range(k)]

def soft(points, r=.1, n=6):
    """Arrotonda le punte di una sagoma, prima di poly(): i giocattoli non pungono."""
    out, k = [], len(points)
    for i, p in enumerate(points):
        a, b, c = Vector(points[i - 1]), Vector(p), Vector(points[(i + 1) % k])
        s, e = b + (a - b) * min(.45, r / (a - b).length), b + (c - b) * min(.45, r / (c - b).length)
        out += [tuple((1-t)**2 * s + 2*t*(1-t) * b + t*t * e) for t in (j / n for j in range(n + 1))]
    return out

def ball(r, m, loc=(0, 0, 0), scale=(1, 1, 1), rot=(0, 0, 0)):
    me = bpy.data.meshes.new('b'); bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=24, radius=r)
    for v in bm.verts: v.co = Vector((v.co.x * scale[0], v.co.y * scale[1], v.co.z * scale[2]))
    bm.to_mesh(me); bm.free(); return link(me, m, loc, rot)

def lathe(profile, m, loc=(0, 0, 0), rot=(0, 0, 0), n=48):
    """Solido di rivoluzione attorno a Y: profile = [(raggio, y), ...] dal basso in alto."""
    vs, fs = [], []
    for r, y in profile:
        for i in range(n): vs.append((r * math.cos(math.tau * i / n), y, r * math.sin(math.tau * i / n)))
    for j in range(len(profile) - 1):
        for i in range(n): fs.append((j*n+i, (j+1)*n+i, (j+1)*n+(i+1) % n, j*n+(i+1) % n))
    fs += [tuple(range(n)), tuple(reversed(range((len(profile)-1)*n, len(profile)*n)))]
    me = bpy.data.meshes.new('l'); me.from_pydata(vs, [], fs)
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = link(me, m, loc, rot); o.modifiers.new('e', 'EDGE_SPLIT').split_angle = math.radians(50); return o

def tube(points, r, m, loc=(0, 0, 0), rot=(0, 0, 0), closed=False):
    """Tubo liscio per i punti 3D dati (archi, manici, corde)."""
    c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '3D'; c.bevel_depth = r; c.bevel_resolution = 8; c.use_fill_caps = True
    s = c.splines.new('NURBS'); s.points.add(len(points) - 1); s.use_cyclic_u = closed; s.use_endpoint_u = True; s.order_u = 4
    for p, co in zip(s.points, points): p.co = (*co, 1)
    t = bpy.data.objects.new('t', c); bpy.context.scene.collection.objects.link(t)
    dg = bpy.context.evaluated_depsgraph_get(); dg.update(); me = bpy.data.meshes.new_from_object(t.evaluated_get(dg)); bpy.data.objects.remove(t)
    me.materials.clear(); return link(me, m, loc, rot)

def group(objs, loc=(0, 0, 0), rot=(0, 0, 0), size=1.):
    e = bpy.data.objects.new('g', None); bpy.context.scene.collection.objects.link(e)
    for o in objs:
        if not o.parent: o.parent = e
    e.location = loc; e.rotation_euler = [math.radians(a) for a in rot]; e.scale = (size,) * 3
    return e

def outline(width=.035):
    """Contorno scuro attorno a tutto cio' che c'e' in scena: chiamarla una volta, alla fine."""
    bpy.context.view_layer.update()
    for o in [o for o in bpy.context.scene.objects if o.type == 'MESH' and not o.get('noink')]:
        me = o.data.copy(); bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bm.normal_update()
        k = o.matrix_world.to_scale().x or 1; moves = [v.normal * width / k for v in bm.verts]
        for v, d in zip(bm.verts, moves): v.co += d
        bmesh.ops.reverse_faces(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        me.materials.clear(); me.materials.append(ink_mat())
        d = bpy.data.objects.new('ink', me); bpy.context.scene.collection.objects.link(d); d.matrix_world = o.matrix_world.copy()
        d.visible_shadow = d.visible_diffuse = d.visible_glossy = d.visible_transmission = False

def _cam(ortho, loc):
    d = bpy.data.cameras.new('c'); d.type = 'ORTHO'; d.ortho_scale = ortho
    o = bpy.data.objects.new('c', d); z = Vector(loc).normalized(); x = Vector((0, 1, 0)).cross(z).normalized()
    o.matrix_world = Matrix((x, z.cross(x), z)).transposed().to_4x4(); o.location = loc   # Y resta in alto
    bpy.context.scene.collection.objects.link(o); bpy.context.scene.camera = o
def flat_cam(w): _cam(w, (0, 0, 20))              # di fronte: per cio' che si taglia in nove (9-slice). w = lato lungo in unita'
def icon_cam(w=2.3): _cam(w, (-4.5, 5.5, 18))     # tre quarti dall'alto a sinistra: si vedono spessore e faccia di sopra

def shoot(path, w, h):
    s = bpy.context.scene; s.render.resolution_x, s.render.resolution_y = w, h; s.render.filepath = path
    bpy.ops.render.render(write_still=True)
