"""Il retino del tasto LANCIA -> retino.png: 4x2 caselle da 256, una per veste della rete (Config.nets) e l'ultima tutta d'oro.
Uso: python retino.py; i singoli restano in UI_WORK."""
import math, os, tempfile
from PIL import Image, ImageFilter
import chrome
from chrome import *

WORK = os.environ.get('UI_WORK') or os.path.join(tempfile.gettempdir(), 'ui_retino')
# cerchio, sacca, impugnatura: stesso ordine di Config.nets
VESTI = [("2C8DF2", "119BDD", "FF3B4E"), ("FF3B4E", "FF8347", "2C8DF2"), ("35D32F", "65CD31", "8A3FF0"),
         ("14B4E8", "19C8EB", "FF4FA8"), ("9A3FF5", "9B60EE", "14C9B4"), ("FF2F9E", "FFB21D", "8A3FF0"),
         ("FFB81E", "F89B09", "FFB81E")]

def retino(cerchio, sacca, presa):
    oro = cerchio == "FFB81E"
    hoop = GOLD() if oro else mat(cerchio, .2, glow=.22)
    filo = mat("FFFFFF", .25, glow=.55)
    telo = mat(sacca, .35, glow=.14, alpha=.96)
    cx, cy, a, b, giro = 16, 30, 76, 60, math.radians(38)
    def bocca(t, k=1.):
        x, y = a*k*math.cos(t), b*k*math.sin(t)
        return (cx + x*math.cos(giro) - y*math.sin(giro), cy + x*math.sin(giro) + y*math.cos(giro), 14*math.sin(t))
    punta = (84, -84, 0)
    def pelle(t, u):                      # dalla bocca (u=0) alla punta (u=1), gonfia
        p = bocca(t)
        return (p[0] + (punta[0]-p[0])*u**1.5 + 10*math.sin(math.pi*u),
                p[1] + (punta[1]-p[1])*u**.9 - 8*math.sin(math.pi*u),
                p[2]*(1-u) + 20*math.sin(t)*math.sin(math.pi*u) - 16*u - 10)
    # il telo della sacca
    n, m = 72, 24
    vs = [tuple(c*chrome.S for c in pelle(math.tau*i/n, j/m*.97)) for j in range(m+1) for i in range(n)]
    fs = [(j*n+i, (j+1)*n+i, (j+1)*n+(i+1) % n, j*n+(i+1) % n) for j in range(m) for i in range(n)]
    me = bpy.data.meshes.new('t'); me.from_pydata(vs, [], fs); liscio(link(me, telo))
    for k in range(12):                   # maglie: due versi di spirali, a rombi
        for v in (1, -1):
            pts = [pelle(math.tau*k/12 + v*u*1.5, u*.97) for u in [j/12 for j in range(13)]]
            noink(T([(x, y, z+3) for x, y, z in pts], 2.3, filo))
    B(10, hoop, *punta[:2], -20)
    # manico
    p0 = bocca(math.radians(196))
    fine = (-100, -92, 6)
    mid = tuple(p0[i] + (fine[i]-p0[i])*.45 for i in range(3))
    T([p0, mid], 9, mat("E8A04A", .35, glow=.12)); T([mid, fine], 14, mat(presa, .25, glow=.2))
    for u in (.25, .55):
        B(14.6, mat("FFFFFF", .2, glow=.6), *(mid[i] + (fine[i]-mid[i])*u for i in range(3)), (.45, 1, 1))
    B(16, GOLD(), *fine)
    T([bocca(math.tau*i/40) for i in range(40)], 11.5, hoop, closed=True)
    noink(T([(x-3, y+4, z+10) for x, y, z in (bocca(math.radians(q)) for q in range(60, 171, 10))], 2.8, mat("FFFFFF", .2, glow=1)))
    B(15, GOLD(), *p0)
    # scia del movimento e una scintilla
    for r, a0, a1, s in ((102, 108, 168, 6), (122, 118, 154, 4.5), (94, 178, 204, 4.5)):
        pts = [(cx + r*math.cos(math.radians(q)), cy - 8 + r*.92*math.sin(math.radians(q)), 0) for q in range(a0, a1+1, 6)]
        T(pts, s, mat("FFFFFF", .2, glow=.95))
    for x, y, r in ((88, 92, 22), (-86, -16, 11)):
        P(ngon(4, r*chrome.S, 90, r*.36*chrome.S, x*chrome.S, y*chrome.S), 8, mat("FFE23A", .2, glow=.75), 2.5, 20)

os.makedirs(WORK, exist_ok=True)
foglio = Image.new('RGBA', (1024, 512))
for i, veste in enumerate(VESTI):
    out = os.path.join(WORK, f'{i}.png')
    start(samples=8); chrome.S = 2.3/256; retino(*veste); outline(4.2*chrome.S); chrome._cam(2.42, (-3, 4, 18))
    shoot(out, 512, 512)
    # Chiude anche il bordo del tessuto traslucido, indispensabile a 40 px.
    img = Image.open(out).convert('RGBa').resize((256, 256), Image.LANCZOS).convert('RGBA')
    bordo = Image.new('RGBA', img.size, '#1B1433')
    bordo.putalpha(img.getchannel('A').filter(ImageFilter.MaxFilter(9)))
    bordo.alpha_composite(img)
    foglio.paste(bordo, (i % 4*256, i//4*256))
foglio.save(os.path.join(chrome.QUI, 'retino.png'), optimize=True)
