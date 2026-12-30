"""Pezzi di cornice dell'interfaccia 3D -> chrome.png (+ chrome_2.png) e chrome.json.
Uso: python chrome.py [nome ...]; i PNG singoli restano in UI_WORK. Vedi lavoro/UI3D.md."""
import json, math, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from functools import partial
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from kit3 import *
from kit3 import _cam

QUI = os.path.dirname(os.path.abspath(__file__))
WORK = os.environ.get('UI_WORK') or os.path.join(tempfile.gettempdir(), 'ui_chrome')
SS = 2          # si rende al doppio e si riduce: contorni puliti
S = 1.          # unita' Blender per pixel del pezzo corrente

# ---------- aiuti in pixel (origine al centro, Y in alto) ----------
def R(w, h, r, cx=0, cy=0): return rrect(w*S, h*S, max(r, .5)*S, 12, cx*S, cy*S)
def C(r, cx=0, cy=0, n=72): return ngon(n, r*S, cx=cx*S, cy=cy*S)
def px(pts): return [(x*S, y*S) for x, y in pts]
def P(pts, depth, m, bevel, z=0, holes=()): return poly(pts, depth*S, m, bevel*S, (0, 0, z*S), holes=holes)
def B(r, m, x=0, y=0, z=0, scale=(1, 1, 1)): return ball(r*S, m, (x*S, y*S, z*S), scale)
def T(pts, r, m, closed=False): return tube([(x*S, y*S, z*S) for x, y, z in pts], r*S, m, closed=closed)
def noink(o): o['noink'] = True; return o
def liscio(o): o.visible_shadow = False; return noink(o)
def bianco(c="D4D4D4"): return mat(c, .25, coat=.45)
def lucido(w, x, y, h=3.5, z=20):     # riflesso sottile: dritto al centro, tondo ai capi (regge il nove)
    liscio(P(R(w, h, h/2, x, y), 1, mat("FFFFFF", .2, glow=1, alpha=.7), .3, z))

# ---------- tasti ----------
def tasto(giu=False):
    top, th = (-4, 138) if giu else (7, 138)
    P(R(150, th, 30, 0, -6), 14, bianco("8E8E8E"), 6, -12)                  # spessore
    P(R(150, th, 30, 0, top), 14, bianco("B8B8B8"), 5, -2)
    P(R(150, th, 30, 0, top), 12, GOLD(), 5, 6, holes=[R(130, th-20, 21, 0, top)])
    P(R(131, th-19, 21, 0, top), 22, bianco(), 10, 4)
    lucido(92, 0, top + th/2 - 22)

def pillola(giu=False):
    P(R(248, 108, 54, 0, -7), 16, bianco("8E8E8E"), 7, -14)
    P(R(248, 108, 54, 0, 7), 16, bianco("B8B8B8"), 6, -2)
    P(R(248, 108, 54, 0, 7), 13, GOLD(), 5.5, 7, holes=[R(226, 86, 43, 0, 7)])
    P(R(227, 87, 43.5, 0, 7), 28, bianco(), 13, 4)
    lucido(150, 0, 36, 5, 26)

def carta():
    P(R(184, 184, 26), 14, bianco("868686"), 4, -12)                         # fondo dell'incavo, fa il contorno
    noink(P(R(150, 150, 20), 4, bianco("A0A0A0"), 2, -5))                    # cuore piu' chiaro
    noink(P(R(180, 180, 24), 22, bianco("D4D4D4"), 9, -2, holes=[R(154, 154, 16)]))  # bordo rialzato
    noink(P(R(160, 46, 13, 0, -56), 18, bianco("686868"), 6, 2))             # targhetta
    noink(P(R(180, 180, 24), 9, GOLD(), 3.5, 9, holes=[R(168, 168, 19)]))
    for sx in (-1, 1):
        for sy in (-1, 1): B(9, GOLD(), sx*77, sy*77, 13, (1, 1, .7))

# ---------- finestra ----------
def quadrantino(x, y, r):
    P(C(r, x, y), 14, GOLD(), 6, 22)
    P(C(r*.68, x, y), 4, mat("FFF1D6", .3), 1.5, 30)
    for i in range(4):
        a = math.tau*i/4
        noink(B(2.2, mat(INK, .4), x + r*.5*math.cos(a), y + r*.5*math.sin(a), 33))
    for a, l in ((145, .4), (38, .52)):
        d = math.radians(a)
        noink(T([(x, y, 35), (x + r*l*math.cos(d), y + r*l*math.sin(d), 35)], 2.2, mat(INK, .4)))
    noink(B(3.4, mat("FF4FA8", .2), x, y, 36))

def smalto(h):
    """Smalto scuro che resta del suo colore: quasi tutto luce propria, niente riflessi grigi."""
    m = mat(h, .9, glow=.7, coat=0); b = m.node_tree.nodes['Principled BSDF'].inputs
    b['Base Color'].default_value = tuple(c*.25 for c in lin(h)[:3]) + (1,); b['Specular IOR Level'].default_value = 0
    return m

def finestra():
    notte = smalto("2A1C66")
    P(R(364, 364, 46), 16, smalto("1E1250"), 6, -16)                # incavo
    P(R(364, 364, 46), 18, notte, 8, -6, holes=[R(288, 288, 26)])
    P(R(376, 376, 52), 28, GOLD(), 13, 4, holes=[R(326, 326, 30)])
    noink(P(R(360, 360, 44), 6, mat("FFD23F", .25, .35, .08), 2.5, 18, holes=[R(351, 351, 40)]))  # filetto
    corda, scura = mat("F2C27A", .55, coat=.2), mat("C98B45", .55, coat=.2)
    T([(x/S, y/S, 6) for x, y in R(314, 314, 28)], 5.5, corda, True)           # parte liscia, si allunga
    for sx in (-1, 1):
        for sy in (-1, 1):
            path = [(x, 157.) for x in range(82, 129, 2)]
            path += [(128 + 29*math.sin(math.radians(a)), 128 + 29*math.cos(math.radians(a))) for a in range(6, 90, 6)]
            path += [(157., y) for y in range(128, 81, -2)]
            for fase, m in ((0, corda), (math.pi, scura)):                     # treccia solo negli angoli
                pts, s, prev = [], 0., path[0]
                for i, (x, y) in enumerate(path):
                    a, b = path[max(i-1, 0)], path[min(i+1, len(path)-1)]
                    tx, ty = b[0]-a[0], b[1]-a[1]; n = math.hypot(tx, ty)
                    s += math.hypot(x-prev[0], y-prev[1]); prev = (x, y)
                    o = 4.6*math.sin(s*math.tau/22 + fase)
                    pts.append((sx*(x - ty/n*o), sy*(y + tx/n*o), 8 + 4.6*math.cos(s*math.tau/22 + fase)))
                T(pts, 4.6, m)
            for x, y, w, h in ((82, 157, 9, 20), (157, 82, 20, 9)):
                P(R(w, h, 4, sx*x, sy*y), 16, GOLD(), 4, 9)
            quadrantino(sx*154, sy*154, 32)

# ---------- testata, nastro, tacca ----------
def codine(w, h, x, m, mm):
    for s in (-1, 1):
        P(px(soft([(s*(x-52), h/2), (s*w, h/2), (s*(w-22), 0), (s*w, -h/2), (s*(x-52), -h/2)][::s], 6)), 10, m, 2.5, -18)
        P(px(soft([(s*(x-30), -h/2+4), (s*x, -h/2+4), (s*x, -h/2-13)][::s], 3)), 5, mm, 2, -11)

def testata():
    for s in (-1, 1):
        cy = -15
        pts = [(s*120, cy+34), (s*186, cy+34), (s*164, cy), (s*186, cy-34), (s*120, cy-34)][::s]
        P(px(soft(pts, 6)), 10, bianco("B4B4B4"), 2.5, -20)
        P(px(soft([(s*118, -36), (s*148, -36), (s*120, -52)][::s], 3)), 6, bianco("6E6E6E"), 2.5, -13)
    P(R(300, 92, 30, 0, 2), 18, bianco("A8A8A8"), 7, -8)
    P(R(300, 92, 30, 0, 10), 12, GOLD(), 5, 6, holes=[R(278, 72, 21, 0, 10)])
    P(R(279, 73, 21.5, 0, 10), 24, bianco(), 11, 2)
    lucido(200, 0, 32, 4, 20)

def nastro():
    codine(94, 56, 70, bianco("BEBEBE"), bianco("707070"))
    P(R(140, 60, 8, 0, 4), 18, bianco(), 7, 0)
    lucido(112, 0, 24, 3, 12)

def tacca(): P(R(42, 26, 11), 18, bianco(), 8, 0); lucido(20, 0, 7, 3, 11)

# ---------- emblema ----------
def piuma(x0, y0, ang, lung, larg, z, s):
    d, n = (math.cos(math.radians(ang)), math.sin(math.radians(ang))), (-math.sin(math.radians(ang)), math.cos(math.radians(ang)))
    def forma(u0, u1, w):
        pts = []
        for i in range(36):
            t = math.tau*i/36; u = (u0+u1)/2 + (u1-u0)/2*math.cos(t)
            v = w/2*math.sin(t)*(1 + .18*math.cos(t))
            pts.append((x0 + s*(d[0]*u + n[0]*v), y0 + d[1]*u + n[1]*v))
        return px(pts[::int(s)])
    P(forma(0, lung, larg), 12, GOLD(), 5, z)
    noink(P(forma(lung*.28, lung*.9, larg*.4), 6, mat("FFE27A", .22, .15, .12), 2.6, z+6))

def ala(x0, y0, s, k=1., z=0):
    """Ala aperta dalla radice (x0, y0) verso destra (s = 1) o sinistra (s = -1: sagoma specchiata, luce uguale)."""
    for i, (a, l, w) in enumerate(((48, 140, 36), (30, 143, 37), (13, 136, 36), (-4, 118, 34), (-21, 94, 32), (-38, 68, 28))):
        piuma(x0, y0 + (2-i)*5*k, a, l*k, w*k, z + i*5, s)
    for i, (a, l) in enumerate(((36, 70), (12, 66), (-14, 52))):
        piuma(x0, y0 + (1-i)*4*k, a, l*k, 25*k, z + 34 + i*4, s)

def clessidra(x, y, size, z):
    g, gl, sabbia = GOLD(), mat("BDEBFF", .05, alpha=.28), mat("FF3FA4", .35, glow=.3)
    o = [lathe([(0,.78),(.62,.78),(.68,.83),(.68,.95),(.6,1.02),(0,1.02)], g), lathe([(0,-1.02),(.6,-1.02),(.68,-.95),(.68,-.83),(.62,-.78),(0,-.78)], g),
         lathe([(.5,-.78),(.54,-.52),(.42,-.27),(.09,0),(.42,.27),(.54,.52),(.5,.78)], gl),
         lathe([(0,-.77),(.47,-.77),(.49,-.54),(.3,-.38),(0,-.22)], sabbia),
         lathe([(0,.03),(.07,.05),(.36,.27),(.46,.45),(0,.5)], sabbia),
         lathe([(.025,-.25),(.025,.03)], sabbia)]
    for a in (8, 172): o.append(lathe([(.075,-.8),(.075,.8)], g, (.62*math.cos(math.radians(a)), 0, .62*math.sin(math.radians(a)))))
    for q in o[2:5]: q['noink'] = True
    group(o, (x*S, y*S, z*S), (12, 0, 0), size*S)

def disco(x, y, r):
    P(C(r, x, y), 14, mat("FF4FA8", .25), 6, -2)
    noink(P(C(r, x, y), 20, GOLD(), 9, 6, holes=[C(r*.82, x, y)]))
    noink(P(C(r*.85, x, y), 8, mat("FFF1D6", .3), 2, 4))
    noink(P(C(r*.56, x, y), 8, GOLD(), 3, 8, holes=[C(r*.5, x, y)]))
    noink(P(C(r*.52, x, y), 4, mat("2A1C66", .3, coat=.2), 1.5, 8))
    for i in range(12):
        a, grande = math.tau*i/12, i % 3 == 0
        noink(T([(x + r*t*math.cos(a), y + r*t*math.sin(a), 11) for t in (.66 if grande else .71, .77)],
                r*(.034 if grande else .018), mat(INK, .4)))
    for i in range(8):
        a = math.tau*(i+.5)/8
        noink(B(r*.04, mat("FFF1D6", .2, glow=.25), x + r*.91*math.cos(a), y + r*.91*math.sin(a), 17))

def gemma(x, y, r, colore, z):
    P(px(soft(ngon(8, r*1.35, 22.5, cx=x, cy=y), 3)), 12, GOLD(), 5, z)
    o = P(px(ngon(8, r, 22.5, cx=x, cy=y)), r*1.1, mat(colore, .06, glow=.18, coat=1), r*.52, z+6)
    o.data.polygons.foreach_set('use_smooth', [False]*len(o.data.polygons))       # sfaccettata
    o.data.normals_split_custom_set([(0, 0, 0)]*len(o.data.loops)); noink(o)
    noink(B(r*.14, mat("FFFFFF", .2, glow=1), x - r*.3, y + r*.34, z + 6 + r*.7))

def fregio():
    for s in (-1, 1): ala(s*56, -18, s, .97, -60)        # dietro il quadrante
    disco(0, -12, 76)
    clessidra(0, -12, 46, 62)
    gemma(0, 74, 17, "FF3B4E", 34); gemma(0, -82, 12, "14C9B4", 34)

def ala_sola(s):
    ala(-s*54, -25, s, .89)
    P(C(17, -s*54, -25), 16, GOLD(), 7, 46); gemma(-s*54, -25, 8, "FF4FA8", 54)

def quadrante(): disco(0, 0, 84)

def lancetta():      # perno a 16 px dal fondo: (16, 80) nell'immagine
    P(px(soft([(-5, -34), (-3.5, 14), (-11, 16), (0, 45), (11, 16), (3.5, 14), (5, -34)][::-1], 3)), 7, GOLD(), 2.4, 0)
    P(C(12.5, 0, -32), 12, GOLD(), 5, 2)
    noink(B(5.5, mat("FF4FA8", .15), 0, -32, 9))

# ---------- tasti tondi, barre, levette ----------
def chiudi(giu=False):
    top = -5 if giu else 5
    P(R(116, 110, 40, 0, -5), 16, mat("A31530", .3), 7, -14)
    P(R(116, 110, 40, 0, top), 14, mat("D92038", .3), 6, -3)
    noink(P(R(116, 110, 40, 0, top), 14, GOLD(), 6, 6, holes=[R(96, 90, 31, 0, top)]))
    P(R(97, 91, 31.5, 0, top), 24, mat("F5213A", .25), 11, 3)
    a, b = 33, 8.5
    croce = [(-b, a), (b, a), (b, b), (a, b), (a, -b), (b, -b), (b, -a), (-b, -a), (-b, -b), (-a, -b), (-a, b), (-b, b)]
    c = math.cos(math.pi/4)
    P(px(soft([((x-y)*c, (x+y)*c + top) for x, y in croce], 7)), 14, mat("FFFFFF", .25, glow=.06), 5.5, 17)

def palla(colore):
    B(33, mat(colore, .35, coat=.25))
    liscio(ball(7*S, mat("FFFFFF", .2, glow=1, alpha=.75), (-11*S, 14*S, 34*S), (1.4, .75, .2), (0, 0, 35)))

def tubo():
    P(R(240, 46, 23), 14, mat("140A34", .2), 6, -10)
    P(R(244, 52, 26), 14, mat("4A3AA0", .15), 6, -2, holes=[R(232, 40, 20)])
    for s in (-1, 1):
        P(R(24, 58, 9, s*114), 30, GOLD(), 10, 4)
        P(R(7, 60, 3, s*101), 32, mat("FFD23F", .2, .3, .1), 3, 4)

def liquido():
    P(R(188, 42, 21), 36, bianco(), 17, 0)
    lucido(150, 0, 11, 5, 20)

def levetta(on):
    verde = "35D32F" if on else "FF3B4E"
    P(R(152, 76, 38, 0, -3), 18, mat("20A01C" if on else "B3192E", .3), 8, -14)
    P(R(152, 76, 38, 0, 2), 14, GOLD(), 6, -3)
    P(R(136, 62, 31, 0, 2), 12, mat(verde, .2), 5, 3)
    x = 36 if on else -36
    P(C(34, x, -1), 16, mat("D9C39A", .3), 7, 14)
    P(C(33, x, 4), 24, mat("FFF1D6", .18), 11, 22)
    P(C(12, x, 4), 6, mat(verde, .2), 2.6, 36)

def casella():
    P(R(120, 120, 22), 10, mat("170D3E", .5, coat=.1), 3, -8)
    P(R(120, 120, 22), 16, mat("4A3AA0", .25), 6.5, 0, holes=[R(104, 104, 15)])

def piastra():      # righe e riquadri: spessore sotto, bordo rialzato, fondo appena incavato
    P(R(122, 118, 24, 0, -3), 16, bianco("8C8C8C"), 5, -14)
    P(R(122, 114, 24, 0, 3), 14, bianco("E6E6E6"), 6, 0)
    P(R(106, 98, 17, 0, 3), 12, bianco(), 3, 2)
    lucido(60, 0, 53, 3, 10)

def pedana():
    viola, scuro, g = mat("8A3FF0", .22), mat("4B1FA0", .3), GOLD()
    def d(r0, r1, y0, y1, m, b=4):
        lathe([(0, y0*S), ((r0-b)*S, y0*S), (r0*S, (y0+b)*S), (r1*S, (y1-b)*S), ((r1-b)*S, y1*S), (0, y1*S)], m, (0, 5*S, 0), n=96)
    d(116, 114, -34, -18, g); d(112, 108, -19, 6, viola, 5); d(113, 111, 5, 14, g, 3); d(96, 95, 13, 18, scuro, 2); d(70, 68, 17, 22, viola, 2)
    for i in range(12):
        a = math.tau*(i+.5)/12
        B(5.5, mat("FFF1D6", .15, glow=.5), 111*math.sin(a), -1, 111*math.cos(a))

def moneta():
    P(C(29, 1.5, -2), 8, mat("C9860A", .3, .35), 3, -6)
    P(C(29, -.5, .5), 9, GOLD(), 4, 0, holes=[C(21, -.5, .5)])
    P(C(22, -.5, .5), 5, mat("FFD23F", .22, .25, .08), 1.5, -1)
    P(px(soft([(-11, 14), (11, 14), (3, 0), (11, -13), (-11, -13), (-3, 0)][::-1], 3)), 6, mat("FFF1D6", .2, .2, .1), 2, 4)

def granello():
    B(11, mat("FF7FC4", .2, glow=.3), scale=(1.1, 1, .9))
    noink(B(3, mat("FFFFFF", .2, glow=1), -4, 4, 11))

# ---------- disegnati con PIL: solo luce ----------
def scintilla(w, h):
    y, x = (np.mgrid[0:h, 0:w] + .5) / (w/2) - 1
    star = np.clip((1 - (np.abs(x)**.5 + np.abs(y)**.5)) * 4, 0, 1)
    a = np.maximum(star, np.clip(1 - np.hypot(x, y)/.8, 0, 1)**2 * .85)
    rgb = np.dstack([np.full_like(a, 255), 235 + 20*star, 160 + 95*np.clip(star*1.5 - .3, 0, 1)])
    return Image.fromarray(np.dstack([rgb, a*255]).round().astype(np.uint8), 'RGBA')

def riflesso(w, h):
    a = Image.new('L', (w*4, h*4), 0); d = ImageDraw.Draw(a)
    d.rounded_rectangle((26*4, 16*4, (w-26)*4, 25*4), 18, fill=150)
    d.rounded_rectangle((34*4, 46*4, (w-34)*4, 49*4), 6, fill=60)
    a = a.filter(ImageFilter.GaussianBlur(5)).resize((w, h), Image.LANCZOS)
    im = Image.new('RGBA', (w, h), (255, 255, 255, 0)); im.putalpha(a); return im

# ---------- elenco: nome -> (w, h, scena, strato, slice) ----------
PEZZI = {}
def pezzo(nome, w, h, f, sl=None, strato=None): PEZZI[nome] = (w, h, f, strato, sl)
def doppio(base, w, h, f, sl):
    for st in ('faccia', 'orlo'): pezzo(f'{base}_{st}', w, h, f, sl, st)

doppio('tasto', 160, 160, tasto, [44, 44, 44, 52])
doppio('tasto_giu', 160, 160, partial(tasto, True), [44, 52, 44, 44])
doppio('pillola', 256, 128, pillola, [64, 60, 64, 66])
doppio('carta', 192, 192, carta, [40, 40, 40, 70])
pezzo('finestra', 384, 384, finestra, [112, 112, 112, 112])
doppio('testata', 384, 128, testata, [90, 52, 90, 58])
pezzo('fregio', 384, 200, fregio)
pezzo('ala_sx', 160, 160, partial(ala_sola, -1)); pezzo('ala_dx', 160, 160, partial(ala_sola, 1))
pezzo('quadrante', 176, 176, quadrante); pezzo('lancetta', 32, 96, lancetta)
pezzo('chiudi', 128, 128, chiudi); pezzo('chiudi_giu', 128, 128, partial(chiudi, True))
pezzo('palla', 72, 72, partial(palla, "FF3B4E")); pezzo('palla_verde', 72, 72, partial(palla, "35D32F"))
pezzo('tubo', 256, 64, tubo, [40, 30, 40, 30])
pezzo('liquido', 192, 48, liquido, [26, 20, 26, 20])
pezzo('riflesso', 256, 64, riflesso, [48, 30, 48, 30], 'pil')
pezzo('levetta_on', 160, 88, partial(levetta, True)); pezzo('levetta_off', 160, 88, partial(levetta, False))
pezzo('nastro', 192, 80, nastro, [60, 24, 60, 30])
pezzo('casella', 128, 128, casella, [32, 32, 32, 32])
pezzo('piastra', 128, 128, piastra, [34, 32, 34, 40])
pezzo('tacca', 48, 32, tacca, [16, 14, 16, 14])
pezzo('pedana', 256, 128, pedana)
pezzo('moneta', 64, 64, moneta)
pezzo('scintilla', 64, 64, scintilla, None, 'pil')
pezzo('granello', 32, 32, granello)
TINGIBILI = {n for n, p in PEZZI.items() if p[3] == 'faccia'} | {'liquido', 'nastro', 'tacca', 'piastra'}

def neutro(im):
    """Grigio neutro e chiaro per i pezzi da tingere (moltiplica); il contorno d'inchiostro resta com'e'."""
    a = np.asarray(im).astype(float); rgb = a[..., :3]
    lum = rgb @ [.3, .55, .15]
    k = 246 / np.percentile(lum[(a[..., 3] > 250) & (lum > 90)], 92)
    peso = np.clip((lum - 50)/50, 0, 1)[..., None]
    viva = 255*(np.clip(lum*k, 0, 255)/255)**.6      # ombre leggere: tingendo, il grigio spegne il colore
    rgb[:] = rgb*(1-peso) + viva[..., None]*peso
    return Image.fromarray(a.round().astype(np.uint8), 'RGBA')

def rendi(nome):
    global S
    w, h, f, strato, _ = PEZZI[nome]
    out = os.path.join(WORK, nome + '.png')
    if strato == 'pil': f(w, h).save(out); return
    start(); S = 2.5 / max(w, h); f(); outline(3*S)
    if strato:
        oro = GOLD()
        for o in bpy.context.scene.objects:
            if o.type != 'MESH': continue
            m = o.data.materials[0]
            if strato == 'faccia' and m == oro: o.visible_camera = False
            if strato == 'orlo' and m != oro:
                if m.name == 'ink': o.hide_render = True
                else: o.is_holdout = True
    flat_cam(2.5)
    if nome == 'pedana': _cam(2.5, (0, 4.3, 15))
    shoot(out, w*SS, h*SS)
    im = Image.open(out).convert('RGBa').resize((w, h), Image.LANCZOS).convert('RGBA')
    (neutro(im) if nome in TINGIBILI else im).save(out)

def impacchetta():
    """Primo posto libero dall'alto, pezzi grandi per primi, 4 px di aria."""
    fogli, dati = [], {}
    for n in sorted(PEZZI, key=lambda n: (-PEZZI[n][0]*PEZZI[n][1], n)):
        w, h, _, _, sl = PEZZI[n]
        for i in range(len(fogli) + 1):
            if i == len(fogli): fogli.append((Image.new('RGBA', (1024, 1024)), []))
            foglio, presi = fogli[i]
            posti = sorted({(y, x) for x in [0] + [a+c+4 for a, b, c, d in presi] for y in [0] + [b+d+4 for a, b, c, d in presi]})
            posto = next(((x, y) for y, x in posti if x+w <= 1024 and y+h <= 1024 and
                          all(x >= a+c+4 or x+w+4 <= a or y >= b+d+4 or y+h+4 <= b for a, b, c, d in presi)), None)
            if posto: break
        x, y = posto; presi.append((x, y, w, h))
        foglio.paste(Image.open(os.path.join(WORK, n + '.png')).convert('RGBA'), (x, y))
        dati[n] = {'x': x, 'y': y, 'w': w, 'h': h, **({'slice': sl} if sl else {}), **({'foglio': i+1} if i else {})}
    for i, (foglio, _) in enumerate(fogli): foglio.save(os.path.join(QUI, f'chrome_{i+1}.png' if i else 'chrome.png'), optimize=True)
    json.dump({n: dati[n] for n in PEZZI}, open(os.path.join(QUI, 'chrome.json'), 'w'), indent=1)
    print('fogli:', len(fogli))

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
            assert r.returncode == 0 and 'Traceback' not in r.stderr, f'{n}: {r.stderr[-1500:]}'
        with ThreadPoolExecutor(3) as ex: list(ex.map(uno, da))
        impacchetta()
