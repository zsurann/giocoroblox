"""Ossature (nomi di pezzi fissi) e animazioni comuni gia' tarate.

Un pet sceglie l'ossatura e cambia solo `mosse`: ampiezza, velocita, peso, andatura, extra, coda.
Lato "S" = -X, "D" = +X. Zampe: zampaS/zampaD, oppure zampaAS/AD (davanti) e zampaPS/PD (dietro).
"""

import json
import math
from pathlib import Path

import numpy as np

FPS = 30
_COMUNI = ("corpo", "testa", "palpebre", "extra")
OSSATURE = {  # nome -> (pezzi ammessi, vola)
    "bipede_ali": (_COMUNI[:3] + ("alaS", "alaD", "coda", "zampaS", "zampaD"), True),
    "quadrupede": (_COMUNI + ("coda", "zampaAS", "zampaAD", "zampaPS", "zampaPD"), False),
    "uccello": (_COMUNI + ("alaS", "alaD", "coda", "zampaS", "zampaD"), True),
    "insetto": (_COMUNI + ("alaS", "alaD", "zampaS", "zampaD"), True),
    "galleggiante": (_COMUNI + ("pinnaS", "pinnaD", "coda"), True),
    "corsa": (_COMUNI + ("braccioS", "braccioD", "coda", "zampaS", "zampaD"), False),
    "umanoide": (_COMUNI + ("braccioS", "braccioD", "zampaS", "zampaD"), False),
}
LUNGHE = {"idle": 90, "passo": 30, "volo": 30, "felice": 66}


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
Z3 = (0, 0, 0)


class Rig:
    def __init__(self, kind, pieces, lid=(0, 0, 0), mosse=None):
        allowed, self.flies = OSSATURE[kind]
        wrong = [n for n in pieces if n not in allowed]
        assert not wrong, f"pezzi {wrong} non previsti dall'ossatura {kind}: {allowed}"
        self.kind, self.pieces, self.lid = kind, pieces, np.array(lid, float)
        m = dict(ampiezza=1.0, velocita=1.0, peso=1.0, andatura="passo", extra=1.0, coda="y")
        m.update(mosse or {})
        self.m = m
        self.parent = {}
        for n, p in pieces.items():
            default = None if n.startswith("zampa") or n == "corpo" else "corpo"
            if n in ("palpebre", "extra") and "testa" in pieces:
                default = "testa"
            self.parent[n] = p.get("parent", default)
        names = ["idle", "passo", "felice"] + (["volo"] if self.flies else [])
        self.anims = {a: max(2, round(LUNGHE[a] / (1 if a == "felice" else m["velocita"]))) for a in names}

    def pose(self, anim, f):
        n = self.anims[anim]
        t = f * LUNGHE[anim] / n  # fotogramma della taratura di base
        pose = POSE[anim](self, t)
        k = self.m["ampiezza"]
        out = {}
        for name, (move, turn) in pose.items():
            if name in ("palpebre", "root"):
                out[name] = (move, turn)
            else:
                out[name] = (tuple(np.multiply(move, k)), tuple(np.multiply(turn, k)))
        return out

    def matrices(self, pose):
        done = {}

        def get(n):
            if n is None or n not in self.pieces and n != "root":
                n = "root"
            if n not in done:
                t, r = pose.get(n, (Z3, Z3))
                if n == "root":
                    c, parent = np.array((0, 1.6, 0.0)), np.eye(4)
                else:
                    c, parent = np.array(self.pieces[n]["pivot"], float), get(self.parent[n])
                done[n] = parent @ T(t) @ T(c) @ R(*r) @ T(-c)
            return done[n]

        return {n: get(n) for n in self.pieces}

    def at(self, anim, f):
        return self.matrices(self.pose(anim, f))

    def blink(self, c):
        """Spostamento delle palpebre: 0 nascoste, 1 chiuse."""
        return tuple(-self.lid * c)


def sides(pose, rig, name, up=0.0, sweep=0.0, swing=0.0):
    """Un'appendice a destra e a sinistra: `up` alza verso fuori, `sweep` porta indietro, `swing` avanti/indietro."""
    for suffix, s in (("S", -1), ("D", 1)):
        pose[name + suffix] = (Z3, (swing, s * sweep, s * up))


def limbs(pose, rig, up, sweep=0.0, swing=0.0):
    """Ali, pinne e braccia insieme, ognuna con la sua ampiezza."""
    sides(pose, rig, "ala", up, sweep)
    sides(pose, rig, "pinna", up * 0.7, sweep * 0.6 + swing * 0.3)
    sides(pose, rig, "braccio", max(0.0, up) * 1.6, 0, swing)


def legs(rig):
    """(nome, lato, fase del passo) di ogni zampa presente."""
    phase = {"zampaS": 0.0, "zampaD": 0.5, "zampaAS": 0.0, "zampaPD": 0.0, "zampaAD": 0.5, "zampaPS": 0.5}
    if rig.m["andatura"] == "balzo":
        phase.update({"zampaAS": 0.0, "zampaAD": 0.08, "zampaPS": 0.42, "zampaPD": 0.5})
    return [(n, -1 if n.endswith("S") else 1, phase[n]) for n in rig.pieces if n.startswith("zampa")]


def tail(rig, a, b=0.0):
    """Coda: `a` di lato, `b` su/giu' (le code da cetaceo hanno `coda: "x"` e battono in verticale)."""
    if rig.m["coda"] == "ventaglio":  # ondeggia sul suo piano e si piega solo indietro: non entra mai nella testa
        return (Z3, (min(0, b) * 0.6, a * 0.2, a * 0.6))
    return (Z3, (b, a, 0)) if rig.m["coda"] == "y" else (Z3, (a + b, 0, 0))


def idle(rig, f):
    b = wave(f, 45)
    tilt = keys(f, (0, 0), (22, 0), (36, 14), (60, 14), (76, 0), (90, 0))
    closed = max(keys(f, (10, 0), (12, 1), (14, 1), (16, 0)), keys(f, (64, 0), (66, 1), (68, 0), (70, 1), (72, 0)))
    x = rig.m["extra"]
    pose = {
        "corpo": ((0, 0.028 * b, 0), (1.2 * b, 0, 0)),
        "testa": ((0, 0.035 * wave(f, 45, 0.12), 0), (-1.5 * wave(f, 45, 0.15) - tilt * 0.3, tilt * 0.5, tilt)),
        "palpebre": (rig.blink(closed), Z3),
        "coda": tail(rig, 9 * wave(f, 45, 0.2), 3 * wave(f, 90, 0.25)),
        "extra": (Z3, (x * 5 * wave(f, 45, 0.3), 0, x * 3 * wave(f, 90, 0.1))),
    }
    limbs(pose, rig, 6 * wave(f, 45, 0.18), 3 * wave(f, 90), 4 * wave(f, 45, 0.3))
    if rig.kind == "galleggiante":
        # galleggia sempre sopra il suolo, mai sotto la posa a riposo
        pose["root"] = ((0, 0.12 * (1 - math.cos(2 * math.pi * f / 90)), 0), (0, 0, 2 * wave(f, 90)))
    return pose


def saltello(rig, u):
    """Saltello pesante con un colpo d'ala: accucciata, stacco, arco, atterraggio schiacciato."""
    n, p = 30, rig.m["peso"]
    high = keys(u, (0, 0), (5, 0), (8, 0.35), (13, 0.72), (18, 0.45), (21, 0), (n, 0))
    squat = p * keys(u, (0, 0), (5, -0.14), (8, 0.05), (13, 0), (20, 0.02), (22, -0.19), (25, 0.03), (n, 0))
    lag = p * keys(u, (0, 0), (6, -0.05), (10, -0.08), (15, 0.04), (21, 0.06), (23, -0.1), (26, 0.04), (n, 0))
    lean = keys(u, (0, 0), (5, 8), (10, -9), (16, 2), (21, 7), (23, 6), (n, 0))
    flap = keys(u, (0, 0), (5, 30), (10, -24), (15, 22), (20, 34), (23, -16), (26, 8), (n, 0))
    wag = keys(u, (0, 0), (6, 10), (11, -16), (16, -4), (21, 16), (25, -9), (n, 0))
    air = keys(u, (5, 0), (10, 1), (18, 0.4), (21, 0))
    pose = {
        "root": ((0, high, 0), Z3),
        "corpo": ((0, squat, 0), (lean * 0.6, 0, 0)),
        "testa": ((0, lag, 0), (keys(u, (0, 0), (5, 6), (11, -9), (18, 2), (22, 11), (26, -3), (n, 0)), 0, 0)),
        "palpebre": (rig.blink(keys(u, (20, 0), (22, 1), (24, 1), (26, 0))), Z3),
        "coda": tail(rig, 6 * wave(u, n), wag),
        "extra": (Z3, (rig.m["extra"] * wag, 0, 0)),
    }
    for name, side, _ in legs(rig):
        pose[name] = ((side * -squat * 0.25, 0.1 * air, -0.04 * air), (24 * air, 0, side * 6 * air))
    limbs(pose, rig, flap, 6 * air, -lean * 2)
    return pose


def walk(rig, f):
    """Quadrupede: coppie in diagonale (o balzo davanti/dietro), corpo che rimbalza a ogni appoggio."""
    n, p, bound = 30, rig.m["peso"], rig.m["andatura"] == "balzo"
    beat = n if bound else n / 2
    bob = wave(f, beat, 0.2)
    pose = {
        "root": ((0, (0.3 if bound else 0.07) * max(0, bob), 0), (7 * wave(f, n, 0.45) if bound else 0, 0, 0 if bound else 3 * wave(f, n))),
        "corpo": ((0, p * 0.06 * min(0, bob), 0), (2 * wave(f, beat, 0.35), 0, 0)),
        "testa": ((0, p * 0.07 * wave(f, beat, 0.38), 0), (5 * wave(f, beat, 0.4), 0, 0 if bound else 4 * wave(f, n, 0.25))),
        "palpebre": (Z3, Z3),
        "coda": tail(rig, 16 * wave(f, n, 0.3), 9 * wave(f, beat, 0.45)),
        "extra": (Z3, (rig.m["extra"] * 14 * wave(f, beat, 0.5), 0, rig.m["extra"] * 6 * wave(f, n, 0.35))),
    }
    for name, side, phase in legs(rig):
        s, c = wave(f, n, phase), math.cos(2 * math.pi * (f / n - phase))
        pose[name] = ((0, 0.2 * max(0, c), 0.17 * s), (-14 * s, 0, 0))
    limbs(pose, rig, 8 * wave(f, beat), 0, 22 * wave(f, n))
    return pose


def scurry(rig, f):
    """Insetto: passetti fitti, ali che vibrano."""
    pose = walk(rig, (f * 2) % 30)
    pose["root"] = ((0, 0.05 * max(0, wave(f, 7.5)), 0), (0, 0, 3 * wave(f, 15)))
    for name, side, phase in legs(rig):  # un pezzo = tutte le zampe di un lato: remano, non dondolano
        s, c = wave(f, 15, phase), math.cos(2 * math.pi * (f / 15 - phase))
        pose[name] = ((0, 0.11 * max(0, c), 0.1 * s), (-4 * s, -side * 7 * s, side * 7 * max(0, c)))
    limbs(pose, rig, 5 + 5 * wave(f, 5), 2 * wave(f, 5, 0.25))
    return pose


def swim(rig, f, fast=1.0):
    """Chi galleggia: avanza a onde, la coda spinge e le pinne remano."""
    n = 30
    return {
        "root": ((0, 0.25 + 0.18 * fast * wave(f, n), 0), (4 * fast * wave(f, n, 0.2), 4 * wave(f, n, 0.1), 3 * wave(f, n, 0.3))),
        "corpo": (Z3, (2 * wave(f, n, 0.25), 0, 0)),
        "testa": (Z3, (-4 * wave(f, n, 0.35), -3 * wave(f, n, 0.2), 0)),
        "palpebre": (Z3, Z3),
        "coda": tail(rig, 16 * fast * wave(f, n / 2 if fast > 1 else n, 0.35)),
        "extra": (Z3, (rig.m["extra"] * 8 * wave(f, n, 0.5), 0, 0)),
        "pinnaS": (Z3, (0, -14 * wave(f, n / 2, 0.2), -(10 + 24 * fast * wave(f, n / 2)) * 0.7)),
        "pinnaD": (Z3, (0, 14 * wave(f, n / 2, 0.2), (10 + 24 * fast * wave(f, n / 2)) * 0.7)),
    }


def run(rig, f):
    """Corsa su due zampe, busto in avanti e coda a contrappeso."""
    n, p = 30, rig.m["peso"]
    pose = {
        "root": ((0, 0.22 * abs(wave(f, n)), 0), Z3),
        "corpo": ((0, -p * 0.05 * (1 - abs(wave(f, n))), 0), (11 + 2 * wave(f, n / 2), 0, 5 * wave(f, n))),
        "testa": ((0, p * 0.05 * wave(f, n / 2, 0.3), 0), (-8 + 3 * wave(f, n / 2, 0.3), -4 * wave(f, n, 0.1), 0)),
        "palpebre": (Z3, Z3),
        "coda": tail(rig, 14 * wave(f, n, 0.3), -6 + 6 * wave(f, n / 2, 0.3)),
        "extra": (Z3, (rig.m["extra"] * 10 * wave(f, n / 2, 0.4), 0, 0)),
    }
    for name, side, phase in legs(rig):
        s, c = wave(f, n, phase), math.cos(2 * math.pi * (f / n - phase))
        pose[name] = ((0, 0.28 * max(0, c), 0.2 * s), (-28 * s + 18 * max(0, c), 0, 0))
    limbs(pose, rig, 6)
    for name, d in (("braccioS", -1), ("braccioD", 1)):  # braccia alternate alle gambe
        pose[name] = (Z3, (-d * 30 * wave(f, n), 0, d * 8))
    return pose


def waddle(rig, f):
    """Omino: dondola, alza un piede per volta, braccia opposte."""
    pose = run(rig, f)
    pose["root"] = ((0, 0.12 * abs(wave(f, 30)), 0), (0, 5 * wave(f, 30), 7 * wave(f, 30, 0.05)))
    pose["corpo"] = (Z3, (3, 0, 0))
    pose["testa"] = (Z3, (0, 0, -6 * wave(f, 30, 0.15)))
    for name, side, phase in legs(rig):
        c = math.cos(2 * math.pi * (f / 30 - phase))
        pose[name] = ((0, 0.18 * max(0, c), 0.1 * wave(f, 30, phase)), (-12 * wave(f, 30, phase), 0, 0))
    # braccia aperte di lato: su/giu' (rz) e avanti/indietro (ry), alternate
    pose["braccioS"] = (Z3, (0, 16 * wave(f, 30), -6 - 20 * wave(f, 30)))
    pose["braccioD"] = (Z3, (0, 16 * wave(f, 30), 6 - 20 * wave(f, 30)))
    return pose


def passo(rig, f):
    gait = {"quadrupede": walk, "insetto": scurry, "galleggiante": swim, "corsa": run, "umanoide": waddle}
    return gait.get(rig.kind, saltello)(rig, f)


def volo(rig, f):
    if rig.kind == "galleggiante":
        pose = swim(rig, f, 1.4)
        pose["root"] = ((0, 0.9 + 0.22 * wave(f, 30), 0), (8 * wave(f, 30, 0.2), 0, 8 * wave(f, 30, 0.45)))
        return pose
    n, buzz = 30, rig.kind == "insetto"
    beat = wave(f, n / 5 if buzz else n / 2)
    pose = {
        "root": ((0, 0.9 - 0.13 * wave(f, n / 2, 0.08), 0), (17 + 3 * wave(f, n, 0.2), 0, 4 * wave(f, n))),
        "corpo": (Z3, (2 * wave(f, n / 2, 0.2), 0, 0)),
        "testa": ((0, 0.04 * wave(f, n / 2, 0.3), 0), (-17 - 3 * wave(f, n / 2, 0.25), 0, -2 * wave(f, n, 0.15))),
        "palpebre": (Z3, Z3),
        "coda": tail(rig, 11 * wave(f, n, 0.25), -8 + 13 * wave(f, n / 2, 0.3)),
        "extra": (Z3, (rig.m["extra"] * 10 * wave(f, n / 2, 0.45), 0, 0)),
    }
    for name, side, phase in legs(rig):
        pose[name] = ((0, 0.04 * wave(f, n / 2, 0.3 + phase / 5), 0), ((8 if buzz else 36) + (4 if buzz else 9) * wave(f, n / 2, 0.35 + phase / 5), 0, side * (12 if buzz else 7)))
    limbs(pose, rig, 8 + (22 if buzz else 36) * beat, 10 * wave(f, n / 2, 0.25), 20)
    return pose


def felice(rig, f):
    """Accucciata, salto, giro su se stesso a occhi chiusi, atterraggio morbido e saltino."""
    n, p = 66, rig.m["peso"]
    high = keys(f, (8, 0), (12, 0.6), (22, 1.45), (30, 1.45), (40, 0), (44, 0), (50, 0.3), (56, 0))
    squat = p * keys(f, (0, 0), (8, -0.2), (12, 0.08), (18, 0), (39, 0.02), (42, -0.23), (47, 0.04), (56, -0.07), (62, 0.01), (n - 1, 0))
    spin = keys(f, (12, 0), (36, 360))
    eyes = keys(f, (12, 0), (14, 1), (48, 1), (51, 0))
    up = keys(f, (0, 0), (8, -18), (13, 34), (18, 12), (23, 34), (28, 12), (33, 36), (39, 30), (43, -22), (49, 12), (56, -6), (62, 0))
    air = keys(f, (8, 0), (14, 1), (34, 1), (40, 0))
    wag = keys(f, (0, 0), (8, 12), (15, -20), (30, 6), (40, 22), (45, -14), (51, 9), (58, 0))
    pose = {
        "root": ((0, high, 0), (0, 0 if f >= 36 else spin, 0)),
        "corpo": ((0, squat, 0), (keys(f, (0, 0), (8, 10), (14, -9), (36, -5), (42, 10), (48, -3), (56, 0)), 0, 0)),
        "testa": (
            (0, p * keys(f, (8, 0), (14, -0.07), (24, 0.05), (39, 0.06), (43, -0.13), (48, 0.05), (56, 0)), 0),
            (keys(f, (0, 0), (8, 9), (16, -13), (36, -9), (43, 13), (49, -5), (58, 0)), 0, keys(f, (40, 0), (50, -8), (58, 0))),
        ),
        "palpebre": (rig.blink(eyes), Z3),
        "coda": tail(rig, 20 * wave(f, 22) * air, wag),
        "extra": (Z3, (-rig.m["extra"] * 28 * air + wag * 0.4, 0, 0)),
    }
    for name, side, _ in legs(rig):
        pose[name] = ((side * (0.05 * air - squat * 0.2), 0.1 * air, 0), (-16 * air, 0, side * 14 * air))
    limbs(pose, rig, up, -8 * air, -50 * air)
    return pose


POSE = {"idle": idle, "passo": passo, "volo": volo, "felice": felice}


def export_json(rig, path):
    """Per pezzo e fotogramma [x, y, z, rx, ry, rz]: pezzo.CFrame = CFrame.new(x,y,z) * fromEulerAnglesXYZ * riposo."""
    out = {"fps": FPS, "ossatura": rig.kind, "angoli": "gradi, CFrame.fromEulerAnglesXYZ", "anims": {}}
    for name, n in rig.anims.items():
        loop = name != "felice"
        # i cicli si chiudono, "felice" parte e finisce a riposo: nessuno scatto
        first, last = rig.at(name, 0), rig.at(name, n if loop else n - 1)
        assert all(np.abs(first[p] - last[p]).max() < 0.03 for p in first), f"{name}: il ciclo non si chiude"
        tracks = {p: [] for p in rig.pieces}
        for f in range(n):
            for p, m in rig.at(name, f).items():
                tracks[p].append([round(float(x), 3) for x in (*m[:3, 3], *euler(m))])
        out["anims"][name] = {"frames": n, "loop": loop, "pieces": tracks}
    Path(path).write_text(json.dumps(out, separators=(",", ":")))
