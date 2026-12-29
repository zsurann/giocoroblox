"""Fregi bianchi/grigi (il gioco li colora): drip.png 1024x128, rays.png 512x512, sand.png 256x256."""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
S = 4  # disegnati in grande e ridotti

def save(grey, alpha, name):
    Image.merge('LA', (grey, alpha)).convert('RGBA').save(f'{HERE}/{name}.png', optimize=True)

def drip():
    W, H = 1024 * S, 128 * S
    rnd = random.Random(5)
    x = np.arange(W) / W * 2 * math.pi
    edge = (30 + 7 * np.sin(x * 5) + 4 * np.sin(x * 13 + 1.7)) * S  # periodica: si ripete senza cuciture
    m = Image.new('L', (W * 3, H), 0); d = ImageDraw.Draw(m)
    d.polygon([(i, edge[i % W]) for i in range(0, W * 3, 8)] + [(W * 3, -10), (0, -10)], fill=255)
    drops, pos = [], 20
    while pos < 990:  # le colate: collo stretto e goccia tonda in fondo
        drops.append((pos, rnd.uniform(50, 112), rnd.uniform(8, 15)))
        pos += rnd.uniform(46, 96)
    grains = []
    for px, tip, r in drops:
        for off in (0, W, 2 * W):
            cx, cy, R = px * S + off, (tip - r) * S, r * S
            d.polygon([(cx - R * 1.1, 0), (cx + R * 1.1, 0), (cx + R * .62, cy), (cx - R * .62, cy)], fill=255)
            d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=255)
        if tip < 90: grains.append((px + rnd.uniform(-3, 3), tip + rnd.uniform(9, 16), rnd.uniform(2.5, 4.5)))
    m = m.filter(ImageFilter.GaussianBlur(5 * S)).point(lambda v: 255 if v > 120 else 0)  # raccordi morbidi
    d = ImageDraw.Draw(m)
    for px, py, r in grains:
        for off in (0, W, 2 * W):
            d.ellipse([(px - r - 1.5) * S + off, (py - r - 1.5) * S, (px + r + 1.5) * S + off, (py + r + 1.5) * S], fill=255)
    mask = m.crop((W, 0, W * 2, H))
    # corpo bianco, ombra grigia in fondo alle gocce, bordo scuro
    wide = m.filter(ImageFilter.MinFilter(3))
    for _ in range(3 * S): wide = wide.filter(ImageFilter.MinFilter(3))
    inner = wide.crop((W, 0, W * 2, H))
    up = Image.new('L', (W, H), 255); up.paste(inner.crop((0, 9 * S, W, H)), (0, 0))  # inner spostato in su
    a = np.array(mask); i = np.array(inner) > 0; u = np.array(up) > 0
    g = np.full((H, W), 255, np.uint8)
    g[~u] = 205
    g[~i] = 100
    im = Image.fromarray(g); d = ImageDraw.Draw(im)
    for px, tip, r in drops:  # riflesso su ogni goccia
        d.ellipse([(px - r * .5) * S, (tip - r * 1.6) * S, (px - r * .15) * S, (tip - r * .8) * S], fill=255)
    for _ in range(2600):  # granelli di sabbia
        gx, gy, r = rnd.uniform(0, 1024), rnd.uniform(0, 110), rnd.uniform(.6, 1.7)
        X, Y = int(gx * S), int(gy * S)
        if i[min(Y, H - 1), min(X, W - 1)]:
            d.ellipse([X - r * S, Y - r * S, X + r * S, Y + r * S], fill=rnd.choice((190, 215, 255)))
    save(im.resize((1024, 128), Image.BOX), Image.fromarray(a).resize((1024, 128), Image.BOX), 'drip')

def rays():
    N = 512 * S
    y, x = np.mgrid[0:N, 0:N].astype(np.float32) / S - 256 + .5 / S
    r = np.hypot(x, y); t = np.arctan2(y, x)
    wedge = np.clip((np.cos(t * 14) - .05) * 3.0, 0, 1)
    fade = np.clip((254 - r) / 190, 0, 1) ** 1.2
    core = np.clip(1 - r / 110, 0, 1) ** 1.5
    a = np.clip(wedge * fade + core, 0, 1) * 255
    save(Image.new('L', (512, 512), 255), Image.fromarray(a.astype(np.uint8)).resize((512, 512), Image.BOX), 'rays')

def sand():
    N = 256 * S
    m = Image.new('L', (N, N), 0); d = ImageDraw.Draw(m)
    def wrap(f):
        for ox in (-N, 0, N):
            for oy in (-N, 0, N): f(ox, oy)
    def glass(cx, cy, s, ang):
        c, n = math.cos(ang), math.sin(ang)
        parts = [[(-.46, -.7), (.46, -.7), (.46, -.55), (.12, -.08), (.12, .08), (.46, .55), (.46, .7), (-.46, .7), (-.46, .55), (-.12, .08), (-.12, -.08), (-.46, -.55)],
                 [(-.68, -1.05), (.68, -1.05), (.68, -.82), (-.68, -.82)], [(-.68, .82), (.68, .82), (.68, 1.05), (-.68, 1.05)]]
        for P in parts:
            wrap(lambda ox, oy: d.polygon([((cx + (a * c - b * n) * s) * S + ox, (cy + (a * n + b * c) * s) * S + oy) for a, b in P], fill=255))
    for row in range(4):  # a scacchiera, passo 64
        for col in range(4):
            cx, cy = col * 64 + 16 + (32 if row % 2 else 0), row * 64 + 24
            glass(cx, cy, 17, (.35 if (row + col) % 2 else -.35))
    rnd = random.Random(2)
    for _ in range(110):
        px, py, r = rnd.uniform(0, 256), rnd.uniform(0, 256), rnd.uniform(.8, 2.2)
        if any(abs((px - (c * 64 + 16 + (32 if w % 2 else 0)) + 128) % 256 - 128) < 17 and abs((py - (w * 64 + 24) + 128) % 256 - 128) < 20 for w in range(4) for c in range(4)): continue
        wrap(lambda ox, oy: d.ellipse([(px - r) * S + ox, (py - r) * S + oy, (px + r) * S + ox, (py + r) * S + oy], fill=190))
    save(Image.new('L', (256, 256), 255), m.resize((256, 256), Image.BOX), 'sand')

drip(); rays(); sand()
