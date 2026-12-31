#!/usr/bin/env python
"""Alfabeto 3D del nome del pet: latino, cirillico, greco, segni e targa, nello stile delle cifre di glifi.py.
Uso (dalla cartella del gioco): python art/scoperta/lettere.py   (bpy, numpy, Pillow, fontTools)
Legge src/lingue/Texts.csv per sapere quali caratteri servono; scrive art/scoperta/out/letter.glb, lettere.json (misure) e
src/shared/Letters.luau (carattere -> pezzi). Il font (M PLUS Rounded 1c Black e, per cio' che gli manca, Nunito
Black; OFL, .claude/licenses) si scarica in out/."""

import subprocess
import csv
import json
import unicodedata
import urllib.request
from pathlib import Path

import numpy as np
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

import glifi
from motore import OUT, save

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[1]
RAW = "https://raw.githubusercontent.com/google/fonts/main/ofl/"
FONTS = {"MPLUSRounded1c-Black.ttf": "mplusrounded1c/", "Nunito.ttf": "nunito/Nunito%5Bwght%5D.ttf"}
BOLD = 0.012  # ingrossa: il tratto si avvicina a quello delle cifre
# uguali a una lettera latina: nessun pezzo in piu'
TWINS = dict(zip("АВЕЅІЈКМНОРСТХҺΑΒΕΖΗΙΚΜΝΟΡΤΥΧ", "ABESIJKMHOPCTXHABEZHIKMNOPTYX"))
SYSTEM = set("ar hi th ja ko zh-hans zh-hant bn my ka km si".split())


class Flat(BasePen):
    """Contorni del font come spezzate."""

    def __init__(self, glyphs):
        super().__init__(glyphs)
        self.loops, self.now = [], []

    def _moveTo(self, p):
        self.now = [p]

    def _lineTo(self, p):
        self.now.append(p)

    def _curveToOne(self, a, b, c):
        p = np.array((self.now[-1], a, b, c), float)
        for t in np.linspace(0, 1, 9)[1:]:
            u = 1 - t
            self.now.append(tuple(u**3 * p[0] + 3 * u * u * t * p[1] + 3 * u * t * t * p[2] + t**3 * p[3]))

    def _closePath(self):
        self.loops.append(self.now)

    _endPath = _closePath


def fonts():
    out = []
    OUT.mkdir(exist_ok=True)
    for name, where in FONTS.items():
        path = OUT / name
        if not path.exists():
            urllib.request.urlretrieve(RAW + (where if where.endswith(".ttf") else where + name), path)
        font = TTFont(path)
        if "fvar" in font:
            font = instantiateVariableFont(font, {"wght": 900})
        out.append(font)
    return out


def outline(fs, ch):
    """Anelli della lettera in unita' "maiuscola alta 1", centrati in x; None se nessun font ce l'ha."""
    for font in fs:
        name = font.getBestCmap().get(ord(ch))
        if name is None:
            continue
        glyphs = font.getGlyphSet()
        pen = Flat(glyphs)
        glyphs[name].draw(pen)
        top = Flat(glyphs)
        glyphs[font.getBestCmap()[ord("H")]].draw(top)
        cap = max(y for l in top.loops for _, y in l)
        loops = [np.array(l, float) / cap for l in pen.loops if len(l) > 2]
        if loops:
            return loops
    return None


def shape(loops, step=0.012):
    """(faccia smussata, lastra di contorno dietro, anelli) come glifi.glyph, partendo da contorni chiusi."""
    strokes = [list(l) + [l[0]] for l in loops]
    d, x0, y0, step = glifi.field(strokes, step, extra=-glifi.T)  # distanza pura dal contorno
    X, Y = x0 + step * np.arange(d.shape[1]), y0 + step * np.arange(d.shape[0])
    X, Y = np.meshgrid(X, Y)
    inside = np.zeros(d.shape, bool)
    for l in loops:  # pari/dispari: i buchi si tolgono da soli (le parti sovrapposte del font stanno nei segni)
        for a, b in zip(l, np.roll(l, -1, 0)):
            if a[1] != b[1]:
                cross = (a[1] > Y) != (b[1] > Y)
                edge = a[0] + (Y - a[1]) * (b[0] - a[0]) / (b[1] - a[1])
                inside ^= cross & (edge > X)
    d = np.where(inside, -d, d) - BOLD
    face = glifi.contours(d, x0, y0, step, tol=0.012)
    wide = glifi.contours(d, x0, y0, step, level=glifi.INKW, tol=0.018)
    return glifi.bodies(face, 0.35, 0.05), glifi.bodies(wide, 0.1, 0.02, -0.125), face


def move(item, dx, dy):
    face, back, loops = item
    d = np.array((dx, dy, 0))
    return (face[0] + d, face[1]), (back[0] + d, back[1]), [l + d[:2] for l in loops]


def charset():
    """Ogni carattere latino, cirillico o greco (e la punteggiatura) che i testi possono mostrare."""
    sources = set(subprocess.check_output(["lune", "run", "art/letter-sources"], cwd=GAME, text=True).splitlines())
    seen = set("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    with open(GAME / "src/lingue/Texts.csv", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            if row["Source"] in sources:
                sources.remove(row["Source"])
                for lang, value in row.items():
                    if lang not in SYSTEM:
                        seen.update(value.replace("{1}", "").upper())
    assert not sources, sources
    return sorted(seen - {" "})


def main():
    fs = fonts()
    items, table, missing = {}, {}, []

    def piece(ch):
        name = f"u{ord(ch):04X}"
        if name not in items:
            loops = outline(fs, ch)
            if loops is None:
                return None
            item = shape(loops)
            x = (item[0][0][:, 0].min() + item[0][0][:, 0].max()) / 2
            items[name] = move(item, -x, 0)
        return name

    def mark(ch):
        """Un segno gia' alla sua altezza sopra (o sotto) una maiuscola alta 1, centrato in x."""
        name = f"m{ord(ch):04X}"
        if name not in items:
            # Corno, cediglia e ogonek sono uniti alla sagoma del font. Isolali come tratti curvi.
            hook = {
                "̛": [(-.12, .90), (.04, .96), (.10, 1.12), (.20, 1.10), (.18, .96), (.08, .85), (-.10, .81)],
                "̧": [(-.05, 0), (.07, 0), (.04, -.07), (.14, -.11), (.14, -.22), (.05, -.29), (-.13, -.27), (-.12, -.19), (.04, -.20), (.04, -.15), (-.08, -.12)],
                "̨": [(.02, .02), (.13, 0), (0, -.14), (.02, -.20), (.13, -.18), (.15, -.26), (0, -.30), (-.10, -.25), (-.11, -.14)],
            }
            if ch in hook:
                items[name] = shape([np.array(hook[ch])])
                return name
            # la forma: la lettera composta del font meno la base, i contorni che la base non ha
            for base in ("O", "A", "E", "C", "S", "Z", "U", "I"):
                whole = unicodedata.normalize("NFC", base + ch)
                if len(whole) != 1:
                    continue
                full, plain = outline(fs, whole), outline(fs, base)
                if full is None or plain is None:
                    continue
                high = ch not in "̣̦"
                extra = [l for l in full if (l[:, 1].mean() > 1.02 if high else l[:, 1].mean() < 0.02)]
                if extra:
                    item = shape(extra)
                    pts = np.concatenate(extra)
                    x = (pts[:, 0].min() + pts[:, 0].max()) / 2
                    items[name] = move(item, -x, 0)
                    return name
            return None
        return name

    for ch in charset():
        whole = unicodedata.normalize("NFD", ch)
        base, marks = TWINS.get(whole[0], whole[0]), whole[1:]
        if base.isdigit():
            parts = [f"d{base}"]
        else:
            parts = [piece(base)] + [mark(m) for m in marks]
        if None in parts:  # un segno che non si sa isolare: la lettera intera dal font
            parts = [piece(TWINS.get(ch, ch))]
        if None in parts:
            missing.append(ch)
            continue
        for form in {ch, ch.lower()} | ({"ς"} if ch == "Σ" else set()):
            if len(form) == 1:
                table[form] = " ".join(parts)
    table["ı"] = table["I"]  # i turca senza punto
    for i in range(10):
        table[str(i)] = f"d{i}"

    assert not missing, f"Glifi mancanti: {missing}"

    # la targa dell'etichetta: rettangolo tondo 4 x 1
    r, corners = 0.34, []
    for cx, cy, a0 in ((2, 1, 0), (-2, 1, 90), (-2, 0, 180), (2, 0, 270)):
        a = np.radians(np.linspace(a0, a0 + 90, 7))
        corners += list(zip(cx - np.sign(cx) * r + r * np.cos(a), (1 - r if cy else r) + r * np.sin(a)))
    items["plate"] = shape([np.array(corners)], 0.02)

    meshes, png = glifi.atlas(items, 1024, 13)
    save("letter", meshes, png)
    sizes = {}
    for name, m in meshes.items():
        low, high = m[0].min(0), m[0].max(0)
        sizes[name] = [[round(float(v), 3) for v in (low + high) / 2], [round(float(v), 3) for v in high - low]]
    (HERE / "lettere.json").write_text(json.dumps(sizes, separators=(",", ":")) + "\n")
    q = lambda s: json.dumps(s, ensure_ascii=False)
    rows = "\n".join(f"\t[{q(c)}] = {q(p)}," for c, p in sorted(table.items()))
    (GAME / "src/shared/Letters.luau").write_text(
        "--!strict\n-- Generato da art/scoperta/lettere.py: non modificarlo a mano. Carattere -> pezzi 3D che lo compongono.\n"
        "-- stylua: ignore start\nreturn {\n" + rows + "\n} :: { [string]: string }\n"
    )
    print(len(items), "pezzi,", len(table), "caratteri; senza glifo:", "".join(missing))


if __name__ == "__main__":
    main()
