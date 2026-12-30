"""Manifesto del negozio 1024x384: creature e tesori nella rete d'oro a sinistra, a destra posto per i testi."""
import os, sys
sys.dont_write_bytecode = True
from lib import *
from PIL import ImageEnhance

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 1024, 384
img = gradient(W, H, [(0, '2A0F7A'), (0.55, '7A1FCB'), (1, 'E8368F')])
rays(img, 300, 210, 16, 'FFE9A0', 80, 0.05, 620)
glow(img, 300, 210, 340, 'FFC21F', 215, 0.75)
glow(img, 300, 225, 170, 'FFF6C0', 200, 0.8)
particles(img, 120, 4, sizes=(1, 3), colors=('FFFFFF', 'FFE9A0', '9FE8FF'))
sandstream(img, [(-40, 130), (260, -110), (500, 140), (1060, 30)], 20, 8)

reset()
# creature e tesori nel sacco: le teste spuntano sopra il bordo
model('pal_dragonet', 2.0, loc=(-0.05, 0.25, 0.65), rot=(0, -4, -8), ink=0.022)
model('pal_ticktock', 1.55, loc=(-1.30, -0.05, 0.66), rot=(0, -12, 12), ink=0.022)
model('pal_mammoth', 1.55, loc=(1.28, -0.10, 0.62), rot=(0, 10, -30), ink=0.022)
model('hourglass', 1.45, loc=(0.82, 0.55, 1.05), rot=(0, 24, 10), ink=0.022)
model('crown', 0.62, loc=(-0.02, 0.10, 2.08), rot=(6, -12, 0), ink=0.018)
model('voyage_chest', 1.25, loc=(-0.55, -0.45, 0.05), rot=(0, -8, 14), ink=0.018)
model('pal_raptor', 1.05, loc=(0.55, -0.62, 0.12), rot=(0, 8, -16), ink=0.018)
net((0, 0, 1.10), 2.08, 1.15, 1.28, strands=16)
studio('FF55D0', '35E6FF')
camera((0, 0, 1.12), 15.2, 11, 0, 85)
bag = render(720, 470, 'bag')
bag = ImageEnhance.Color(bag.crop(bag.getbbox())).enhance(1.2)
k = min(580 / bag.width, 352 / bag.height)
bag = bag.resize((round(bag.width * k), round(bag.height * k)), Image.LANCZOS)
layer = Image.new('RGBA', img.size); layer.alpha_composite(bag, (310 - bag.width // 2, 372 - bag.height))
layer = outline(layer, 3)
floor = Image.new('RGBA', img.size); glow(floor, 310, 364, 290, '2A0646', 210, 0.12); img.alpha_composite(floor)
halo(img, layer, 'FFE45A', 15, 1.2)
img.alpha_composite(layer)

sandstream(img, [(-40, 290), (160, 420), (430, 395), (700, 300)], 11, 12)
for box, seed in (((0, 20, 110, 330), 6), ((500, 20, 640, 360), 7)):
    particles(img, 16, seed, box=box, glasses=3, sizes=(2, 5))
particles(img, 24, 9, box=(640, 0, W, H), sizes=(1, 3))
# la parte destra resta calma e scura, per i testi
shade = Image.new('RGBA', img.size, (26, 8, 84, 0))
a = Image.new('L', (W, 1)); a.putdata([round(170 * min(1, max(0, (x - 530) / 220))) for x in range(W)])
shade.putalpha(a.resize(img.size)); img.alpha_composite(shade)
img.convert('RGB').save(f'{HERE}/hero_shop.png', optimize=True)
