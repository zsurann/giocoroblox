#!/usr/bin/env python
"""Foglio di controllo out/foglio_capsule.jpg: capsule chiuse e aperte, e "1 IN 1,000,000,000" in tre colori."""

import io
import math
import tempfile

import bpy
import numpy as np
from PIL import Image, ImageDraw

from motore import OUT, pets, rot

B = lambda p: np.stack((p[:, 0], -p[:, 2], p[:, 1]), 1)


def material(png, tint=None):
    """Senza luci: la texture e' gia' cotta. Retro invisibile come in Roblox."""
    path = tempfile.mktemp(suffix=".png")
    image = Image.open(io.BytesIO(png))
    if tint:  # come MeshPart.Color sotto l'overlay
        top = np.asarray(pets.Image.open(io.BytesIO(pets.overlay(image, (34, 16, 58)))), float) / 255
        base = np.array([int(tint[i : i + 2], 16) for i in (0, 2, 4)]) / 255
        image = Image.fromarray(((base * (1 - top[..., 3:]) + top[..., :3] * top[..., 3:]) * 255).astype(np.uint8))
    image.save(path)
    m = bpy.data.materials.new("m")
    m.use_nodes = True
    t = m.node_tree
    t.nodes.clear()
    N, L = t.nodes.new, t.links.new
    out, mix, geo = N("ShaderNodeOutputMaterial"), N("ShaderNodeMixShader"), N("ShaderNodeNewGeometry")
    tr, em, tex = N("ShaderNodeBsdfTransparent"), N("ShaderNodeEmission"), N("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(path)
    L(tex.outputs["Color"], em.inputs[0])
    L(geo.outputs["Backfacing"], mix.inputs[0])
    L(em.outputs[0], mix.inputs[1])
    L(tr.outputs[0], mix.inputs[2])
    L(mix.outputs[0], out.inputs[0])
    return m


def add(mesh, mat, at=(0, 0, 0), r=None):
    pos, _, uv, index = mesh
    pos = (pos @ r.T if r is not None else pos) + at
    me = bpy.data.meshes.new("m")
    me.from_pydata(B(pos).tolist(), [], index.reshape(-1, 3).tolist())
    layer = me.uv_layers.new(name="uv")
    for d, i in zip(layer.uv, index):
        d.vector = (uv[i, 0], 1 - uv[i, 1])
    me.materials.append(mat)
    bpy.context.collection.objects.link(bpy.data.objects.new("o", me))


def shoot(width, height, span, look=(0, 0, 0), up=14, turn=18):
    scene = bpy.context.scene
    cam = bpy.data.cameras.new("c")
    cam.type, cam.ortho_scale = "ORTHO", span
    ob = bpy.data.objects.new("c", cam)
    scene.collection.objects.link(ob)
    a, e = math.radians(turn), math.radians(up)
    d = np.array((math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e))) * 40 + look
    ob.location = (d[0], -d[2], d[1])
    ob.rotation_euler = (math.pi / 2 - e, 0, a)
    scene.camera = ob
    scene.render.engine, scene.cycles.samples = "CYCLES", 8
    scene.cycles.use_denoising = False
    scene.cycles.transparent_max_bounces = 24
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.render.threads_mode, scene.render.threads = "FIXED", 2
    scene.render.resolution_x, scene.render.resolution_y = width, height
    path = tempfile.mktemp(suffix=".png")
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return Image.open(path).convert("RGBA")


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


W = 320
sheet = Image.new("RGBA", (W * 6, W * 2 + 480), (58, 44, 110, 255))
draw = ImageDraw.Draw(sheet)
for r in range(1, 7):
    if not (OUT / f"capsule_{r}.glb").exists():
        continue
    meshes, png = pets.read_glb(OUT / f"capsule_{r}.glb")
    for row, opened in enumerate((False, True)):
        clear()
        mat = material(png)
        for name, mesh in meshes.items():
            part = name.split("_")[1]
            at, turned = (0, 0, 0), None
            if opened and part == "top":
                at, turned = (0, 2.3, -1.2), rot("x", -48)
            if opened and part == "bottom":
                at = (0, -0.6, 0)
            if opened and part == "core":
                at = (0, -1.3, 0.8)
            if opened and part == "ring":
                at = (0, -0.6, 0)
            add(mesh, mat, at, turned)
        sheet.alpha_composite(shoot(W, W, 10.4 if opened else 8.6, (0, 0.5 if opened else 0, 0)), ((r - 1) * W, row * W))
    draw.text(((r - 1) * W + 8, 6), f"rank {r}", fill="white")

if (OUT / "glyph.glb").exists():
    meshes, png = pets.read_glb(OUT / "glyph.glb")
    width = lambda n: float(meshes[n][0][:, 0].max() - meshes[n][0][:, 0].min())
    for row, tint in enumerate(("FFF4DC", "33E6FF", "FFBE1F")):
        clear()
        mat = material(png, tint)
        names = ["dtext", None] + ["dcomma" if c == "," else f"d{c}" for c in "1,000,000,000"]
        x = 0.0
        for n in names:
            w = 0.35 if n is None else width(n) - 0.04
            if n:
                add(meshes[n], mat, (x + w / 2, 0, 0))
            x += w
        sheet.alpha_composite(shoot(1400, 160, x + 0.6, (x / 2, 0.5, 0), up=6, turn=10), (10, W * 2 + row * 160))
    clear()
    mat = material(png, "FFD23C")
    for i, n in enumerate(("hand_a", "hand_b", "shard_1", "shard_2", "shard_3")):
        add(meshes[n], mat, (i * 1.3, 0, 0))
    sheet.alpha_composite(shoot(500, 260, 7, (2.6, 0.5, 0), up=8, turn=15), (1410, W * 2 + 30))
sheet.convert("RGB").save(OUT / "foglio_capsule.jpg", quality=90)
print(OUT / "foglio_capsule.jpg")
