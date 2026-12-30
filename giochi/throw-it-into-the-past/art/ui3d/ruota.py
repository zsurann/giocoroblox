"""Ruota della fortuna -> ruota_disco.png, ruota_corona.png, ruota_pezzi.png.
Uso: python ruota.py [disco corona freccia mozzo accesa spenta icona]; i singoli restano in UI_WORK (UI_SS=1 per le bozze)."""
import math, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image, ImageFilter
import chrome
from chrome import *

WORK = os.environ.get('UI_WORK') or os.path.join(tempfile.gettempdir(), 'ui_ruota')
SS = int(os.environ.get('UI_SS', 2))
SPICCHI = ["FFB81E", "2C8DF2", "FF4FA8", "35D32F", "8A3FF0", "FF8A1F", "14C9B4", "FF3B4E"]

def polare(r, a): return r*math.cos(math.radians(a)), r*math.sin(math.radians(a))
def anello(r0, r1, depth, m, bevel, z=0): return P(C(r1, n=144), depth, m, bevel, z, holes=[C(r0, n=144)])
def giro(objs, x=0, y=0, a=0): return group(objs, (x*chrome.S, y*chrome.S, 0), (0, 0, a))
def nuovi(f):
    prima = set(bpy.context.scene.objects); f(); return [o for o in bpy.context.scene.objects if o not in prima]

# ---------- disco: smalto dipinto a vertici, cosi' girando la luce non cambia ----------
def liscia(a, b, x):
    t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)

def spicchio(i, colore):
    nr, na = 200, 100
    r = np.linspace(112, 482, nr)[:, None] * np.ones(na)
    a = np.ones((nr, 1)) * np.radians(np.linspace(-22.5, 22.5, na))[None, :]
    lato = (math.radians(22.5) - np.abs(a)) * r
    bordo = np.minimum(np.minimum(lato - 9, 478 - r), r - 128)          # distanza dall'oro
    luce = .66 + .34*liscia(0, 50, bordo)                                # bombatura
    bianco_ = .24*np.exp(-((bordo-24)/11)**2) + .13*np.clip(1 - np.hypot(r-300, r*a)/230, 0, 1)
    q = np.hypot(r*np.cos(a) - 338, r*np.sin(a))                         # incavo per icona e numero
    dentro = 1 - liscia(94, 102, q)
    luce = luce*(1-dentro) + dentro*(.93 - .22*np.clip(q/100, 0, 1)**3)
    bianco_ = bianco_*(1-dentro) + dentro*.17*np.clip(1 - q/80, 0, 1) + .36*np.exp(-((q-103)/3.2)**2)
    c = np.array([int(colore[k:k+2], 16)/255 for k in (0, 2, 4)])
    rgb = np.clip(c[None, None, :]*luce[..., None], 0, 1)
    rgb = rgb + (1-rgb)*np.clip(bianco_, 0, 1)[..., None]
    rgb = np.where(rgb <= .04045, rgb/12.92, ((rgb+.055)/1.055)**2.4)
    t = a + math.radians(90 - 45*i)
    co = np.dstack([r*np.cos(t), r*np.sin(t), np.zeros_like(r)]).reshape(-1, 3) * chrome.S
    facce = [(j*na+k, (j+1)*na+k, (j+1)*na+k+1, j*na+k+1) for j in range(nr-1) for k in range(na-1)]
    me = bpy.data.meshes.new('s'); me.from_pydata(co.tolist(), [], facce)
    col = me.color_attributes.new('c', 'FLOAT_COLOR', 'POINT')
    col.data.foreach_set('color', np.dstack([rgb, np.ones_like(r)]).ravel().astype(np.float32))
    m = bpy.data.materials.get('vertici')
    if not m:
        m = bpy.data.materials.new('vertici'); m.use_nodes = True; t_ = m.node_tree; t_.nodes.clear()
        out, em, at = (t_.nodes.new(n) for n in ('ShaderNodeOutputMaterial', 'ShaderNodeEmission', 'ShaderNodeAttribute'))
        at.attribute_name = 'c'; t_.links.new(at.outputs['Color'], em.inputs[0]); t_.links.new(em.outputs[0], out.inputs[0])
    noink(liscio(link(me, m)))

def disco_ruota():
    g, crema, panna = GOLD(), mat("FFF1D6", .2, glow=.45), mat("FFFFFF", .2, glow=.85)
    for o in [o for o in bpy.context.scene.objects if o.type == 'LIGHT']: bpy.data.objects.remove(o)
    d = bpy.data.lights.new('a', 'AREA'); d.size = 5; d.energy = 260; d.color = (1, .97, .92)   # solo di fronte
    o = bpy.data.objects.new('a', d); o.location = (0, 0, 5); bpy.context.scene.collection.objects.link(o)
    for i, c in enumerate(SPICCHI):
        spicchio(i, c)
        a = 90 - 45*i
        liscio(P(ngon(4, 30*chrome.S, a, 8*chrome.S, *px([polare(200, a)])[0]), 6, panna, 2, 8))
        for s in (-1, 1):
            liscio(B(6, panna, *polare(222, a + s*8), 6, (1, 1, .6)))
            liscio(B(4.5, panna, *polare(178, a + s*10), 6, (1, 1, .6)))
        for da in (-9, -3, 3, 9): B(7, crema, *polare(456, a+da), 8, (1, 1, .7))
        b = a + 22.5                                                    # costola d'oro
        giro(nuovi(lambda: P(R(362, 17, 8, 300), 20, g, 8, 8)), a=b)
        B(17, g, *polare(474, b), 20, (1, 1, .7)); B(7, mat("FFFFFF", .2, glow=.6), *polare(474, b), 32, (1, 1, .6))
    anello(476, 504, 30, g, 13, 6)
    anello(487, 493, 8, mat("FFD23F", .25, .3, .25), 2.5, 20)
    for k in range(32):
        if k % 4 != 2: B(5.5, crema, *polare(490, 11.25*k), 23, (1, 1, .7))
    anello(112, 134, 24, g, 10, 10)
    P(C(118), 14, smalto("2A1C66"), 5, 2)
    for k in range(24): noink(B(4, crema, *polare(100, 15*k), 12))
    return 4

# ---------- corona ----------
def corda(r, spess, z, n=128):
    for fase, m in ((0, mat("F2C27A", .5, glow=.12, coat=.2)), (math.pi, mat("C98B45", .5, glow=.08, coat=.2))):
        pts = []
        for i in range(n*7):
            t = i/(n*7); o = math.sin(t*n*math.pi + fase)
            x, y = polare(r + spess*o, 360*t); pts.append((x, y, z + spess*math.cos(t*n*math.pi + fase)))
        noink(T(pts, spess, m, True))

def voluta(x0, y0, verso, a0, r0, spira, z, spess):
    pts = []
    for i in range(48):
        t = i/47; a = a0 + verso*spira*t; rr = r0*(1 - .72*t)
        pts.append((x0 + rr*math.cos(math.radians(a)), y0 + rr*math.sin(math.radians(a)), z))
    T(pts, spess, GOLD()); B(spess*1.55, GOLD(), pts[-1][0], pts[-1][1], z)

def corona():
    g, viola = GOLD(), mat("5A24C8", .25, glow=.14)
    # angoli: ali aperte verso fuori, riccioli e gemma
    for k, c in enumerate(("FF4FA8", "14C9B4", "FF4FA8", "14C9B4")):
        def angolo():
            ala(0, 0, 1, 1.04, -40)
            for s in (-1, 1):
                voluta(18, s*84, -s, -s*90 + s*180, 34, 300, -18, 9)
        giro(nuovi(angolo), *polare(492, 45 + 90*k), 45 + 90*k)
        x, y = polare(518, 45 + 90*k)
        P(C(34, x, y), 18, g, 8, 16); gemma(x, y, 19, c, 24)
    anello(430, 500, 30, mat("C9860A", .3, .35, .05), 8, -16)          # spessore
    anello(447, 486, 14, viola, 5, 2)                                   # canale di smalto
    anello(482, 503, 34, g, 9.5, 6)
    anello(430, 451, 36, g, 9.5, 8)
    corda(440.5, 5.6, 28)
    anello(495, 500, 8, mat("FFE27A", .22, .2, .2), 2, 22)
    for k in range(24):
        x, y = polare(466, 15*k + 90)
        P(C(28, x, y, 36), 22, g, 8, 12)                                # sede
        noink(P(C(18.5, x, y, 36), 6, mat("2A0F55", .35), 2, 22))
        x, y = polare(466, 15*k + 97.5)
        gemma(x, y, 8.5, ("FF4FA8", "14C9B4", "FF8A1F", "2C8DF2")[k % 4], 14)
    # clessidra in basso
    for s in (-1, 1):
        voluta(s*92, -462, s, 90 + s*90, 38, 320, 44, 9)
        voluta(s*138, -474, -s, 90 - s*60, 22, 300, 38, 7)
    nuovo = nuovi(lambda: disco(0, -445, 62))
    group(nuovo, (0, 0, 40*chrome.S))
    clessidra(0, -445, 46, 120)
    return 4

# ---------- ritagli ----------
def goccia(r, punta, cy):
    return px([(x, y + cy) for x, y in (polare(r, a) for a in range(-35, 216, 6))] + [(-11, punta+10), (-4, punta), (4, punta), (11, punta+10)])

def freccia():                      # 160x200, perno a (80, 60) = (0, 40)
    g = GOLD()
    P(goccia(55, -96, 40), 26, g, 9, 0)
    noink(P(goccia(42, -76, 40), 26, mat("F5213A", .22, glow=.08), 8, 12))
    P(C(26, 0, 40), 16, g, 7, 26); gemma(0, 40, 13, "FFB81E", 34)
    liscio(P(R(7, 40, 3.5, -17, -5), 2, mat("FFFFFF", .2, glow=.8, alpha=.6), .8, 25))
    return 4

def mozzo():
    disco(0, 0, 90)
    clessidra(0, 0, 50, 60)
    return 3.5

def lampadina(accesa):
    if accesa:
        liscio(B(20, mat("FFD84A", .2, glow=1.0)))
        liscio(B(11, mat("FFFBE0", .2, glow=1.5), -2, 2, 14))
    else:
        B(20, mat("D08A22", .12, glow=.08, coat=1))
        noink(B(5, mat("FFF1D6", .2, glow=.5), -6, 7, 19, (1.3, .8, .4)))
    return 2.5

def icona():                        # tre quarti: unita' = pixel di un 256
    g = GOLD()
    def ruota():
        P(C(111, 0, -8), 46, mat("E08A00", .4, .1, .45), 9, -34)
        for i, c in enumerate(SPICCHI):
            a = 90 - 45*i
            noink(P(px([(0, -8)] + [(x, y-8) for x, y in (polare(94, a - 22.5 + 5.625*k) for k in range(9))]), 26, mat(c, .22, glow=.16), 4, -6))
            giro(nuovi(lambda: noink(P(R(84, 8, 4, 48), 10, g, 4, 8))), 0, -8, a + 22.5)
        anello_ = P(C(108, 0, -8), 26, g, 10, 3, holes=[C(87, 0, -8)])
        for k in range(8):
            x, y = polare(98, 45*k + 22.5); noink(B(7.5, mat("FFF6C8", .2, glow=.8), x, y - 8, 18))
        noink(P(C(30, 0, -8), 24, g, 10, 14)); gemma(0, -8, 15, "FF3B4E", 24)
    ruota()
    P(goccia(33, 38, 92), 22, g, 8, 36)
    noink(P(goccia(23, 52, 92), 22, mat("F5213A", .22, glow=.1), 9, 44))
    noink(B(9, mat("FFF6C8", .2, glow=.6), 0, 94, 56, (1, 1, .7)))
    return 6.5

# nome -> (w, h, scena, campioni, foglio pezzi x, y)
PEZZI = {'disco': (1024, 1024, disco_ruota, 32), 'corona': (1024, 1024, corona, 32),
         'freccia': (160, 200, freccia, 48, 0, 0), 'mozzo': (192, 192, mozzo, 48, 160, 0),
         'accesa': (64, 64, lambda: lampadina(True), 48, 0, 208), 'spenta': (64, 64, lambda: lampadina(False), 48, 64, 208),
         'icona': (256, 256, icona, 48, 256, 256)}

def rendi(nome):
    w, h, f, campioni = PEZZI[nome][:4]
    out = os.path.join(WORK, nome + '.png')
    start(campioni); chrome.S = 2.5 / max(w, h)
    k = max(SS, 4) if w < 100 else SS
    contorno = f(); outline(contorno*chrome.S)
    if nome == 'icona': chrome._cam(2.66, (-4.5, 5.5, 18))
    else: flat_cam(2.5)
    shoot(out, w*k, h*k)
    im = Image.open(out).convert('RGBa').resize((w, h), Image.LANCZOS).convert('RGBA')
    if nome == 'accesa':                                                 # alone caldo
        y, x = (np.mgrid[0:h, 0:w] + .5 - w/2) / (w/2)
        a = np.clip(1 - np.hypot(x, y), 0, 1)**1.1 * 1.0
        alone = Image.fromarray(np.dstack([np.full_like(a, 255), np.full_like(a, 214), np.full_like(a, 80), a*255]).astype(np.uint8), 'RGBA')
        alone.alpha_composite(im); im = alone
    im.save(out)

def impacchetta():
    foglio = Image.new('RGBA', (512, 512))
    for n, v in PEZZI.items():
        im = Image.open(os.path.join(WORK, n + '.png')).convert('RGBA')
        if len(v) == 4: im.save(os.path.join(chrome.QUI, f'ruota_{n}.png'), optimize=True)
        else: foglio.paste(im, v[4:])
    foglio.save(os.path.join(chrome.QUI, 'ruota_pezzi.png'), optimize=True)

if __name__ == '__main__':
    os.makedirs(WORK, exist_ok=True)
    args = sys.argv[1:]
    if args[:1] == ['--uno']: rendi(args[1])
    else:
        assert all(n in PEZZI for n in args), 'pezzi: ' + ' '.join(PEZZI)
        da = args or list(PEZZI)
        da += [n for n in PEZZI if n not in da and not os.path.exists(os.path.join(WORK, n + '.png'))]
        def uno(n):
            r = subprocess.run([sys.executable, os.path.abspath(__file__), '--uno', n], env={**os.environ, 'UI_WORK': WORK}, capture_output=True, text=True)
            assert r.returncode == 0 and 'Traceback' not in r.stderr, f'{n}: {r.stderr[-2000:]}'
        with ThreadPoolExecutor(2) as ex: list(ex.map(uno, da))
        impacchetta()
