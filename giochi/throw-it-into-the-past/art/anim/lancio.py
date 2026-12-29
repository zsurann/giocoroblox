"""I tre gesti di chi lancia la rete, animati in Blender ed esportati in src/shared/Gestures.luau.

Uso: python art/anim/lancio.py <cartella di lavoro> [--senza-foto]     (serve bpy 5.x, e Pillow per i fogli)
Tutto è in coordinate Roblox (X destra, Y su, -Z avanti, origine nell'HumanoidRootPart); in Blender
(x, y, z) diventa (x, -z, y). Gli angoli sono gradi di CFrame.fromEulerAnglesYXZ, come li legge Web.pose.
"""

import math
import sys
from pathlib import Path

import bpy
from mathutils import Euler, Matrix, Vector

OUT = Path(sys.argv[1] if len(sys.argv) > 1 else "build/anim").resolve()
OUT.mkdir(parents=True, exist_ok=True)
GAME = Path(__file__).resolve().parents[2]
FPS = 30
M = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # Roblox -> Blender


def b(v):
    return M @ Vector(v)


# R15 standard (Blocky): giunto -> (genitore, posizione a riposo)
JOINTS = {
    "Root": (None, (0, -1.0, 0)),
    "Waist": ("Root", (0, -0.6, 0)),
    "Neck": ("Waist", (0, 1.0, 0)),
}
for side, s in (("Right", 1), ("Left", -1)):
    JOINTS[side + "Shoulder"] = ("Waist", (1.0 * s, 0.763, 0))
    JOINTS[side + "Elbow"] = (side + "Shoulder", (1.5 * s, 0.035, 0))
    JOINTS[side + "Wrist"] = (side + "Elbow", (1.5 * s, -0.725, 0))
    JOINTS[side + "Hip"] = ("Root", (0.5 * s, -1.0, 0))
    JOINTS[side + "Knee"] = (side + "Hip", (0.5 * s, -1.822, 0))
    JOINTS[side + "Ankle"] = (side + "Knee", (0.5 * s, -2.748, 0))
ORDER = sorted(JOINTS, key=lambda n: (0 if n == "Root" else 1 if n == "Waist" else 2, n.endswith("Ankle"), n.endswith("Knee")))
TAILS = {"Root": (0, -0.6, 0), "Waist": (0, 1.0, 0), "Neck": (0, 2.0, 0)}
for side, s in (("Right", 1), ("Left", -1)):
    TAILS[side + "Shoulder"] = JOINTS[side + "Elbow"][1]
    TAILS[side + "Elbow"] = JOINTS[side + "Wrist"][1]
    TAILS[side + "Wrist"] = (1.5 * s, -1.1, 0)
    TAILS[side + "Hip"] = JOINTS[side + "Knee"][1]
    TAILS[side + "Knee"] = JOINTS[side + "Ankle"][1]
    TAILS[side + "Ankle"] = (0.5 * s, -2.9, -0.4)
ANKLE_UP = 0.252  # dalla pianta del piede alla caviglia
FLOOR = -3.0

# ---------------------------------------------------------------- scheletro, controlli, IK
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = FPS


def link(obj):
    scene.collection.objects.link(obj)
    return obj


rig = link(bpy.data.objects.new("R15", bpy.data.armatures.new("R15")))
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT")
for name in ORDER:
    parent, head = JOINTS[name]
    bone = rig.data.edit_bones.new(name)
    bone.head, bone.tail = b(head), b(TAILS[name])
    bone.align_roll(Vector((0, 1, 0)) if abs((bone.tail - bone.head).normalized().y) < 0.9 else Vector((0, 0, 1)))
    if parent:
        bone.parent = rig.data.edit_bones[parent]
bpy.ops.object.mode_set(mode="OBJECT")
REST = {n: rig.data.bones[n].matrix_local.to_3x3() for n in ORDER}
for bone in rig.pose.bones:
    bone.rotation_mode = "QUATERNION"

targets, constraints = {}, []
for side, s in (("Right", 1), ("Left", -1)):
    foot = link(bpy.data.objects.new(side + "Foot.IK", None))
    pole = link(bpy.data.objects.new(side + "Knee.Pole", None))
    foot.location = b(JOINTS[side + "Ankle"][1])
    pole.location = b((0.5 * s, -1.8, -6))
    shin = rig.pose.bones[side + "Knee"]
    ik = shin.constraints.new("IK")
    ik.target, ik.pole_target, ik.chain_count, ik.iterations = foot, pole, 2, 2000
    ik.use_stretch = False
    shin.lock_ik_y = shin.lock_ik_z = True  # il ginocchio è una cerniera
    targets[side] = (foot, pole)
    constraints.append((side, ik))


def update():
    bpy.context.view_layer.update()


def delta(name):
    """Rotazione del pezzo rispetto al riposo, in coordinate Roblox."""
    d = rig.pose.bones[name].matrix.to_3x3() @ REST[name].inverted()
    return M.inverted() @ d @ M


def turn(name, rotation):
    """Mette al giunto la Transform `rotation` (matrice Roblox)."""
    local = M @ rotation @ M.inverted()
    rig.pose.bones[name].rotation_quaternion = (REST[name].inverted() @ local @ REST[name]).to_quaternion()


def yxz(angles):
    x, y, z = (math.radians(a) for a in angles)
    return Matrix.Rotation(y, 3, "Y") @ Matrix.Rotation(x, 3, "X") @ Matrix.Rotation(z, 3, "Z")


# L'angolo del polo dipende dal rollio delle ossa: si prova e si tiene quello col ginocchio avanti senza torsione.
for side, ik in constraints:
    foot, _ = targets[side]
    foot.location = b((JOINTS[side + "Ankle"][1][0], JOINTS[side + "Ankle"][1][1] + 0.5, 0))
    rig.pose.bones["Root"].location = (0, 0, 0)
    best = None
    for angle in (-180, -90, 0, 90):
        ik.pole_angle = math.radians(angle)
        update()
        forward = -(rig.pose.bones[side + "Knee"].head.y) * -1
        twist = delta(side + "Hip").col[0].x
        score = forward + twist
        if best is None or score > best[0]:
            best = (score, angle)
    ik.pole_angle = math.radians(best[1])

# ---------------------------------------------------------------- pose chiave
# root: spostamento x y z e rotazione; spalle, gomiti ecc.: angoli; piedi: x, z a terra, alzata, tallone, punta in fuori
ZERO = dict(
    root=(0, 0, 0), hips=(0, 0, 0), waist=(0, 0, 0), neck=(0, 0, 0),
    rs=(0, 0, 0), ls=(0, 0, 0), re=(0, 0, 0), le=(0, 0, 0), rw=(0, 0, 0), lw=(0, 0, 0),
    rf=(0.5, 0, 0, 0, 0), lf=(-0.5, 0, 0, 0, 0),
)


def pose(**over):
    return {**ZERO, **over}


def lasso(p):
    """Il giro sopra la testa. La mano va come (sin p, cos p): la stessa fase della rete."""
    s, c = math.sin, math.cos
    return pose(
        root=(0.2 * s(p - 0.6), -0.3 + 0.07 * c(2 * p), 0.02 + 0.17 * c(p - 0.6)),
        hips=(0, 9 * s(p - 0.5), -4 * s(p - 0.6)),
        waist=(3 + 7 * c(p - 0.4), 15 * s(p - 0.3), -7 * s(p - 0.3)),
        neck=(13 - 6 * c(p - 0.4), -18 * s(p - 0.3), 5 * s(p - 0.3)),
        rs=(160 + 18 * c(p), 0, 8 + 20 * s(p)),
        re=(22 + 16 * c(p - 0.9), 0, 0),
        rw=(12 + 24 * s(p - 1.4), 0, 0),
        ls=(28 + 14 * c(p + math.pi - 0.6), 0, -54 - 14 * s(p + math.pi - 0.6)),
        le=(52 + 16 * s(p), 0, 0),
        lw=(14 * s(p - 0.8), 0, 0),
        rf=(0.82, 0.38, 0, 0, -24),
        lf=(-0.7, -0.42, 0, 0, 10),
    )


TWIRL = {frame: lasso(frame / 24 * 2 * math.pi) for frame in range(0, 25, 3)}

STANCE = dict(rf=(0.82, 0.38, 0, 0, -24))  # il piede dietro resta dov'era nel giro
WHIP = {
    0: pose(  # caricato: peso sul piede dietro, il sinistro in aria, braccio lontano
        root=(0.22, -0.3, 0.3), hips=(0, -22, 0), waist=(18, -30, -6), neck=(-6, 44, 4),
        rs=(194, 0, 30), re=(48, 0, 0), rw=(24, 0, 0),
        ls=(104, 0, -14), le=(18, 0, 0),
        lf=(-0.62, -0.55, 0.5, 0, 6), **STANCE,
    ),
    1: pose(
        root=(0.26, -0.33, 0.34), hips=(0, -25, 0), waist=(21, -36, -7), neck=(-8, 52, 4),
        rs=(206, 0, 32), re=(62, 0, 0), rw=(34, 0, 0),
        ls=(100, 0, -12), le=(12, 0, 0),
        lf=(-0.62, -0.9, 0.42, 0, 6), **STANCE,
    ),
    4: pose(  # scatto: affondo sul piede davanti, il braccio passa davanti al corpo, il tallone dietro si alza
        root=(-0.12, -0.58, -0.62), hips=(-6, 16, 0), waist=(-30, 26, 6), neck=(26, -32, -4),
        rs=(104, 0, 4), re=(4, 0, 0), rw=(-24, 0, 0),
        ls=(-42, 0, -44), le=(48, 0, 0),
        lf=(-0.66, -1.35, 0, 0, 4), rf=(0.82, 0.38, 0, -44, -10),
    ),
    7: pose(  # seguito
        root=(-0.18, -0.66, -0.74), hips=(-10, 24, 0), waist=(-40, 34, 8), neck=(34, -44, -6),
        rs=(62, 0, -6), re=(14, 0, 0), rw=(-30, 0, 0),
        ls=(-58, 0, -38), le=(62, 0, 0),
        lf=(-0.66, -1.35, 0, 0, 4), rf=(0.82, 0.38, 0, -52, -4),
    ),
    11: pose(  # assestamento, con un rimbalzo
        root=(-0.08, -0.34, -0.5), hips=(-2, 14, 0), waist=(-14, 17, 3), neck=(20, -22, -2),
        rs=(70, 0, -4), re=(24, 0, 0), rw=(-4, 0, 0),
        ls=(-20, 0, -26), le=(30, 0, 0),
        lf=(-0.66, -1.35, 0, 0, 4), rf=(0.82, 0.38, 0, -22, -14),
    ),
    14: pose(  # si rimette dritto: prima torna il piede davanti, staccato da terra
        root=(0.1, -0.3, -0.06), hips=(0, 6, 0), waist=(-4, 6, 0), neck=(8, -8, 0),
        rs=(30, 0, 4), re=(20, 0, 0), ls=(2, 0, -12), le=(16, 0, 0),
        lf=(-0.58, -0.65, 0.42, 0, 2), rf=(0.82, 0.38, 0, 0, -22),
    ),
    16: pose(
        root=(-0.14, -0.18, 0), waist=(2, 0, 0),
        rs=(12, 0, 2), re=(10, 0, 0), ls=(6, 0, -6), le=(8, 0, 0),
        lf=(-0.5, 0, 0, 0, 0), rf=(0.76, 0.3, 0.06, 0, -18),
    ),
    17: pose(
        root=(-0.16, -0.14, 0), rs=(8, 0, 0), re=(8, 0, 0), ls=(4, 0, -3), le=(6, 0, 0),
        rf=(0.63, 0.16, 0.3, 0, -8),
    ),
    19: pose(),
    20: pose(),
}


def haul(root, waist, neck, arms, elbows, wrists):
    return pose(
        root=root, waist=waist, neck=neck, hips=(waist[0] * 0.2, waist[1] * 0.5, 0),
        rs=(arms[0], 0, -16), ls=(arms[1], 0, 18), re=(elbows[0], 0, 0), le=(elbows[1], 0, 0),
        rw=(wrists, 0, 0), lw=(wrists, 0, 0), rf=(0.8, 0.55, 0, 0, -34), lf=(-0.62, -0.72, 0, 0, 6),
    )


READY = haul((-0.05, -0.36, -0.34), (-18, 6, 0), (24, -6, 0), (124, 108), (10, 18), -10)
PULL = {
    0: READY,
    3: haul((0.02, -0.56, -0.12), (-4, -3, 0), (16, 2, 0), (110, 100), (28, 34), 0),  # prima si siede
    7: haul((0.14, -0.5, 0.46), (26, -20, -4), (-2, 14, 2), (34, 48), (100, 84), 22),  # strattone
    10: haul((0.12, -0.44, 0.4), (21, -16, -3), (2, 11, 2), (30, 44), (106, 90), 18),
    17: haul((0.0, -0.3, -0.12), (-6, 0, 0), (18, 0, 0), (88, 88), (48, 44), -6),
    21: haul((-0.07, -0.34, -0.38), (-21, 8, 0), (26, -8, 0), (128, 112), (6, 14), -14),
    23: READY,
}


def keyframe(keys, loop):
    """Le pose diventano curve sull'armatura; frame_set le interpola."""
    rig.animation_data_clear()
    for frame, p in keys.items():
        for name, values in p.items():
            rig[name] = [float(v) for v in values]
            rig.keyframe_insert(f'["{name}"]', frame=frame)
    for layer in rig.animation_data.action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                for curve in bag.fcurves:
                    if loop:
                        curve.modifiers.new("CYCLES")
                    curve.update()


def solve(p, last):
    """Dai controlli alle Transform di tutti i giunti (IK per le gambe)."""
    for bone in rig.pose.bones:
        bone.rotation_quaternion = (1, 0, 0, 0)
        bone.location = (0, 0, 0)
    for _, ik in constraints:
        ik.mute = False
    hips = yxz(p["hips"])
    turn("Root", hips)
    rig.pose.bones["Root"].location = REST["Root"].inverted() @ b(p["root"])
    local = {"Root": hips, "Waist": yxz(p["waist"]), "Neck": yxz(p["neck"])}
    for side, key in (("Right", "r"), ("Left", "l")):
        local[side + "Shoulder"] = yxz(p[key + "s"])
        local[side + "Elbow"] = yxz(p[key + "e"])
        local[side + "Wrist"] = yxz(p[key + "w"])
    for name, rotation in local.items():
        turn(name, rotation)
    for side in ("Right", "Left"):  # l'IK parte da un ginocchio già piegato, se no una gamba dritta non sa dove andare
        turn(side + "Knee", yxz((-30, 0, 0)))
    feet = {}
    for side, key, s in (("Right", "r", 1), ("Left", "l", -1)):
        x, z, lift, heel, out = p[key + "f"]
        flat = Matrix.Rotation(math.radians(out), 3, "Y")
        tilt = flat @ Matrix.Rotation(math.radians(heel), 3, "X")
        toe = Vector((x, FLOOR + max(lift, 0), z)) + flat @ Vector((0, 0, -0.5))
        ankle = toe + tilt @ Vector((0, ANKLE_UP, 0.5))
        foot, pole = targets[side]
        foot.location = b(ankle)
        pole.location = b(ankle + flat @ Vector((0.1 * s, 1.2, -6)))
        feet[side] = (tilt, ankle)
    update()
    for side in ("Right", "Left"):
        tilt, ankle = feet[side]
        hip, knee = delta(side + "Hip"), delta(side + "Knee")
        got = M.inverted() @ rig.pose.bones[side + "Knee"].tail
        assert (got - ankle).length < 0.06, f"{side}: il piede non arriva ({(got - ankle).length:.3f})"
        local[side + "Hip"] = local["Root"].inverted() @ hip
        local[side + "Knee"] = hip.inverted() @ knee
        local[side + "Ankle"] = knee.inverted() @ tilt
    out = {}
    for name in ORDER:
        compat = last.get(name, Euler((0, 0, 0), "ZXY"))
        key = {"RightShoulder": "rs", "LeftShoulder": "ls"}.get(name)
        if key and name not in last:
            compat = Euler([math.radians(v) for v in p[key]], "ZXY")
        euler = local[name].to_euler("ZXY", compat)
        last[name] = euler
        out[name] = [math.degrees(a) for a in euler]
        rebuilt = yxz(out[name])  # il verso è quello di Roblox?
        assert max((rebuilt.col[i] - local[name].col[i]).length for i in range(3)) < 1e-4, name
    out["offset"] = list(p["root"])
    return out


def action(keys, frames, loop):
    keyframe(keys, loop)
    result, last = [], {}
    for frame in range(frames + 1):
        scene.frame_set(frame)
        result.append(solve({name: list(rig[name]) for name in ZERO}, last))
    if loop:
        result[-1] = result[0]
    return result


GESTURES = {
    "twirl": action(TWIRL, 24, True),
    "whip": action(WHIP, 20, False),
    "pull": action(PULL, 23, True),
}

# in piedi la gamba è tutta tesa e l'IK lascia qualche decimo di grado: il lancio finisce a zero esatto
GESTURES["whip"][-2:] = [{n: [0, 0, 0] for n in [*ORDER, "offset"]} for _ in range(2)]

# ---------------------------------------------------------------- esportazione
NAMES = ORDER


def number(v, digits):
    text = f"{v:.{digits}f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


lines = [
    "--!strict",
    "-- GENERATO da art/anim/lancio.py (Blender): non modificare a mano, si rigenera.",
    "-- Ogni fotogramma: tre gradi (fromEulerAnglesYXZ) per giunto nell'ordine di `joints`, poi lo spostamento di Root in studs.",
    "-- `twirl` è un giro di fase (2π), `whip` va a 30 al secondo, `pull` è un ciclo di 0.75 s.",
    "local Gestures: { joints: { string }, twirl: { { number } }, whip: { { number } }, pull: { { number } } } = {",
    "\tjoints = {",
    *[f'\t\t"{n}",' for n in NAMES],
    "\t},",
]
for kind, frames in GESTURES.items():
    lines.append(f"\t{kind} = {{")
    for f in frames:
        values = [number(v, 1) for n in NAMES for v in f[n]] + [number(v, 3) for v in f["offset"]]
        lines.append("\t\t{ " + ", ".join(values) + " },")
    lines.append("\t},")
lines += ["}", "", "return Gestures", ""]
(GAME / "src/shared/Gestures.luau").write_text("\n".join(lines))
print({k: len(v) for k, v in GESTURES.items()})

# ---------------------------------------------------------------- manichino e fogli di fotogrammi


def material(name, rgb):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*rgb, 1)
    mat.use_nodes = True
    node = mat.node_tree.nodes["Principled BSDF"]
    node.inputs["Base Color"].default_value = (*rgb, 1)
    node.inputs["Roughness"].default_value = 0.7
    return mat


SKIN, SHIRT, PANTS, SHOE = material("skin", (1, 0.55, 0.1)), material("shirt", (0.02, 0.25, 0.9)), material("pants", (0.05, 0.6, 0.12)), material("shoe", (0.6, 0.02, 0.05))
RED, DARK, ROPE, GROUND = material("right", (0.9, 0.04, 0.08)), material("eye", (0.01, 0.01, 0.01)), material("rope", (1, 0.8, 0.0)), material("ground", (0.55, 0.75, 0.95))


def box(name, size, center, mat, bone=None):
    bpy.ops.mesh.primitive_cube_add(size=1)
    obj = bpy.context.object
    obj.name = name
    obj.data.transform(Matrix.Diagonal((size[0], size[2], size[1], 1)))
    obj.data.materials.append(mat)
    bevel = obj.modifiers.new("bevel", "BEVEL")
    bevel.width, bevel.segments = min(size) * 0.18, 2
    obj.location = b(center)
    if bone:
        update()
        world = obj.matrix_world.copy()
        obj.parent, obj.parent_type, obj.parent_bone = rig, "BONE", bone
        update()
        obj.matrix_world = world
    return obj


for _, ik in constraints:
    ik.mute = True
rig.animation_data_clear()
for bone in rig.pose.bones:
    bone.rotation_quaternion = (1, 0, 0, 0)
    bone.location = (0, 0, 0)
update()
box("LowerTorso", (2, 0.4, 1), (0, -0.8, 0), PANTS, "Root")
box("UpperTorso", (2, 1.6, 1), (0, 0.2, 0), SHIRT, "Waist")
box("Head", (1.2, 1.15, 1.15), (0, 1.55, 0), SKIN, "Neck")
for x in (-0.25, 0.25):
    box("Eye", (0.14, 0.26, 0.08), (x, 1.66, -0.6), DARK, "Neck")
box("Smile", (0.5, 0.09, 0.08), (0, 1.28, -0.6), DARK, "Neck")
for side, s in (("Right", 1), ("Left", -1)):
    box(side + "UpperArm", (0.95, 1.1, 0.95), (1.5 * s, 0.37, 0), SHIRT, side + "Shoulder")
    box(side + "LowerArm", (0.9, 0.95, 0.9), (1.5 * s, -0.34, 0), SKIN, side + "Elbow")
    box(side + "Hand", (0.9, 0.32, 0.9), (1.5 * s, -0.85, 0), RED if s > 0 else SKIN, side + "Wrist")
    box(side + "UpperLeg", (0.95, 1.05, 0.95), (0.5 * s, -1.42, 0), PANTS, side + "Hip")
    box(side + "LowerLeg", (0.9, 1.0, 0.9), (0.5 * s, -2.28, 0), PANTS, side + "Knee")
    box(side + "Foot", (0.98, 0.3, 1.1), (0.5 * s, -2.85, -0.05), SHOE, side + "Ankle")


def apply(frame):
    for index, name in enumerate(NAMES):
        turn(name, yxz(frame[name]))
    rig.pose.bones["Root"].location = REST["Root"].inverted() @ b(frame["offset"])
    update()


def bake():
    """Un'azione per gesto sulle ossa, per rivederle aprendo il .blend."""
    for kind, frames in GESTURES.items():
        rig.animation_data_clear()
        for index, frame in enumerate(frames):
            apply(frame)
            for bone in rig.pose.bones:
                bone.keyframe_insert("rotation_quaternion", frame=index)
            rig.pose.bones["Root"].keyframe_insert("location", frame=index)
        rig.animation_data.action.name = kind
        rig.animation_data.action.use_fake_user = True


bake()
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "lancio.blend"))
if "--senza-foto" in sys.argv:
    sys.exit()
rig.animation_data_clear()

box("Ground", (300, 0.1, 300), (0, FLOOR - 0.05, 0), GROUND)
for x in range(-4, 5):
    box("line", (0.04, 0.02, 9), (x, FLOOR, 0), SHIRT)
    box("line", (9, 0.02, 0.04), (0, FLOOR, x), SHIRT)

rope = link(bpy.data.objects.new("rope", bpy.data.curves.new("rope", "CURVE")))
rope.data.dimensions, rope.data.bevel_depth = "3D", 0.06
rope.data.materials.append(ROPE)


def string(*strokes):
    rope.data.splines.clear()
    for points in strokes:
        spline = rope.data.splines.new("POLY")
        spline.points.add(len(points) - 1)
        for i, p in enumerate(points):
            spline.points[i].co = (*b(p), 1)


def hand(side):
    bone = rig.pose.bones[side + "Wrist"]
    return M.inverted() @ (bone.head + (bone.tail - bone.head) * 0.45)


camera = link(bpy.data.objects.new("camera", bpy.data.cameras.new("camera")))
scene.camera = camera
camera.data.type, camera.data.ortho_scale = "ORTHO", 8.2
eye, look = b((8, 2.6, -8)), b((0, -0.2, -0.3))
camera.location = eye
camera.rotation_euler = (look - eye).to_track_quat("-Z", "Y").to_euler()
sun = link(bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")))
sun.data.energy, sun.data.angle = 3.2, 0.3
sun.rotation_euler = (b((-3, -7, 4))).to_track_quat("-Z", "Y").to_euler()
world = bpy.data.worlds.new("w")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.75, 0.85, 1, 1)
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.55
scene.render.engine = "CYCLES"
scene.cycles.device, scene.cycles.samples, scene.cycles.use_denoising = "CPU", 8, False
scene.view_settings.view_transform = "Standard"
scene.render.threads_mode, scene.render.threads = "FIXED", 2
scene.render.resolution_x, scene.render.resolution_y = 300, 340

from PIL import Image, ImageDraw

only = [a.split("=")[1] for a in sys.argv if a.startswith("--solo=")]
for kind, frames in GESTURES.items():
    if only and kind not in only:
        continue
    step = 1 if kind == "whip" else 2
    shown = list(range(0, len(frames) - 1, step))
    columns = 6 if kind != "whip" else 7
    rows = math.ceil(len(shown) / columns)
    sheet = Image.new("RGB", (columns * 300, rows * 340), "white")
    for n, index in enumerate(shown):
        apply(frames[index])
        if kind == "twirl":
            phase = index / (len(frames) - 1) * 2 * math.pi
            top = hand("Right")
            loop = [
                (top.x + 1.3 * math.sin(phase) + 1.2 * math.cos(a), top.y + 0.8 + 0.15 * math.sin(a), top.z + 0.3 * math.cos(phase) + 1.2 * math.sin(a))
                for a in (i * math.pi / 12 for i in range(25))
            ]
            string([tuple(top), loop[0]], loop)
        elif kind == "whip":
            h = hand("Right")
            string([tuple(h), (h.x, h.y + 0.2, h.z + 1.2)] if index < 3 else [tuple(h), (0, 2.6, -6)])
        else:
            string([tuple(hand("Right")), tuple(hand("Left")), (0, 6, -7)][::-1], [tuple(hand("Right")), tuple(hand("Right") + Vector((0.2, -1.2, 0.4)))])
        scene.render.filepath = str(OUT / "f.png")
        bpy.ops.render.render(write_still=True)
        tile = Image.open(OUT / "f.png").convert("RGB")
        ImageDraw.Draw(tile).text((6, 6), f"{kind} {index}", fill="black")
        sheet.paste(tile, ((n % columns) * 300, (n // columns) * 340))
    sheet.save(OUT / f"{kind}.png")
    print("foglio", kind)
(OUT / "f.png").unlink(missing_ok=True)
