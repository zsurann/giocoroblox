"""Quadro del pass: la creatura al Portale del tempo. `python hero_season.py [any|dec|jan]` -> hero_season[_mese].png (512x768)."""
import os, re, sys
sys.dont_write_bytecode = True
from lib import *
from PIL import ImageEnhance

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 512, 768
# mese: (cielo alto, mezzo, basso, raggi, luce del portale, controluce, creatura, corona (x, y, z, lato, inclinazione), neve)
LOOKS = {
    'any': ('1B0B66', '8A22D8', 'FF4FA0', 'FFD6FF', '39E6FF', 'FF55D0', 'pal_dragonet', (0.04, -0.14, 1.66, 0.62, -12), False),
    'dec': ('0B1560', '1F7A8C', 'E0203A', 'DFFFF0', '6CFFB0', 'FF3D4D', 'pal_ticktock', (0.0, -0.05, 1.82, 0.56, -6), True),
    'jan': ('071A70', '1C6BE8', '7FE3FF', 'EAFBFF', '7FF4FF', '2F6BFF', 'pal_mammoth', (0.05, -0.30, 1.72, 0.64, -10), True),
}

def season(month):
    top, mid, low, ray, lamp, rim, creature, crown, snow = LOOKS[month]
    img = gradient(W, H, [(0, top), (0.45, mid), (1, low)])
    cx, cy = W / 2, H * 0.43
    rays(img, cx, cy, 14, ray, 70, 0.11, H * 0.75)
    glow(img, cx, cy, 330, lamp, 210)
    particles(img, 120, 3, sizes=(1, 3), colors=('FFFFFF', 'BFE8FF', 'FFE9A0'))

    # Portale: vortice e anello delle ore, resi a parte
    reset(); model('portal_swirl', 3.3, loc=(0, 0.1, 0.1), ink=0); model('portal_a', 3.7, loc=(0, 0, 0), ink=0.03)
    studio(rim, lamp); camera((0, 0, 1.85), 11, 0, 0, 80)
    ring = render(W, W, 'ring')
    big = Image.new('RGBA', img.size); big.alpha_composite(ring.resize((610, 610), Image.LANCZOS), (-49, round(cy) - 305))
    halo(img, big, lamp, 28)
    disc = Image.new('RGBA', img.size); glow(disc, cx, cy, 215, '10063C', 250); img.alpha_composite(disc)
    swirl = Image.new('RGBA', img.size)
    for k in range(3):  # spirale di luce dentro il portale
        d = ImageDraw.Draw(swirl)
        pts = [(cx + (12 + 170 * j / 60) * math.cos(k * 2.1 + j / 11), cy + (12 + 170 * j / 60) * math.sin(k * 2.1 + j / 11)) for j in range(61)]
        d.line(pts, fill=rgb(lamp) + (170,), width=13, joint='curve')
    img.alpha_composite(swirl.filter(ImageFilter.GaussianBlur(5)))
    glow(img, cx, cy + 20, 150, ray, 235)
    img.alpha_composite(outline(big, 3))
    sandstream(img, [(-30, 90), (240, -20), (560, 260), (400, 470)], 24, 5)

    # due clessidre che galleggiano
    reset(); model('hourglass', 1.7, rot=(0, 18, 0), ink=0.035); studio(rim, lamp); camera((0, 0, 0.85), 6, 6, 18)
    glass = outline(render(260, 260, 'hg'), 3)
    for x, y, s, a in ((-12, 56, 150, 0), (392, 140, 118, -38)):
        t = glass.resize((s, s), Image.LANCZOS).rotate(a, Image.BICUBIC, expand=True)
        halo_layer = Image.new('RGBA', img.size); halo_layer.paste(t, (x, y), t); halo(img, halo_layer, 'FFD23F', 14, 1.2); img.alpha_composite(halo_layer)

    # la creatura, coronata
    reset()
    model(creature, 2.15, rot=(0, -5, -14), ink=0.024)
    x, y, z, s, tilt = crown
    model('crown', s, loc=(x, y, z), rot=(8, tilt, 0), ink=0.018)
    studio(rim, lamp); camera((0, 0, 1.2), 8.2, 9, 8, 75)
    hero = render(620, 700, 'hero')
    hero = ImageEnhance.Color(hero.crop(hero.getbbox())).enhance(1.25)
    k = min(470 / hero.width, 500 / hero.height)
    hero = hero.resize((round(hero.width * k), round(hero.height * k)), Image.LANCZOS)
    layer = Image.new('RGBA', img.size); layer.alpha_composite(hero, ((W - hero.width) // 2, 668 - hero.height))
    layer = outline(layer, 5)
    halo(img, layer, ray, 16, 1.3)

    # dune di sabbia del tempo (la creatura ci poggia i piedi)
    def dune(y0, amp, phase, top_c, bot_c):
        line = [(x, y0 + amp * math.sin(x / 95 + phase)) for x in range(-20, W + 40, 8)]
        m = Image.new('L', img.size, 0); ImageDraw.Draw(m).polygon(line + [(W + 40, H + 20), (-20, H + 20)], fill=255)
        g = gradient(W, H, [(0, top_c), (y0 / H - 0.03, top_c), (1, bot_c)]); g.putalpha(m)
        img.alpha_composite(outline(g, 4))
        ImageDraw.Draw(img).line([(x, y + 6) for x, y in line], fill=rgb('FFF6B0') + (255,), width=5, joint='curve')
    dune(628, 16, 0.4, 'FFC62B', 'F0661A')
    shadow = Image.new('RGBA', img.size); glow(shadow, cx, 668, 190, '8A2A10', 200, 0.17); img.alpha_composite(shadow)
    img.alpha_composite(layer)
    dune(700, 15, 3.0, 'FFB01F', 'B83A2A')
    sandstream(img, [(520, 560), (330, 700), (180, 690), (-20, 610)], 15, 9)
    for side, seed in (((0, 180, 70, 640), 11), ((W - 70, 260, W, 640), 12), ((0, 650, W, H), 13)):
        particles(img, 14, seed, box=side, glasses=3, sizes=(2, 5))
    if snow: particles(img, 60, 21, sizes=(2, 6), colors=('FFFFFF', 'E0F6FF'))
    img.convert('RGB').save(f'{HERE}/hero_season{"" if month == "any" else "_" + month}.png', optimize=True)

season(sys.argv[1] if len(sys.argv) > 1 else 'any')
