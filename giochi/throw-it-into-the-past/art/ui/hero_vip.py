"""VIP 512x512, fondo trasparente: la creatura regale con la corona dentro la rete d'oro."""
import os, sys
sys.dont_write_bytecode = True
from lib import *
from PIL import ImageEnhance

HERE = os.path.dirname(os.path.abspath(__file__))
reset()
model('pal_kitsune', 2.5, loc=(0, 0.0, 0.42), rot=(0, 0, -10), ink=0.028)
model('crown', 0.86, loc=(-0.18, -0.30, 1.96), rot=(8, -13, 0), ink=0.026)
net((0, 0, 0.98), 1.40, 1.0, 0.96, rope=0.030, strands=12, sag=0.2)
studio('FF55D0', '35E6FF')
camera((0, 0, 1.4), 12, 11, 8, 85)
hero = render(760, 760, 'vip')
hero = ImageEnhance.Color(hero.crop(hero.getbbox())).enhance(1.2)
k = 476 / max(hero.size)
hero = hero.resize((round(hero.width * k), round(hero.height * k)), Image.LANCZOS)
img = Image.new('RGBA', (512, 512))
img.alpha_composite(hero, ((512 - hero.width) // 2, (512 - hero.height) // 2))
img = outline(img, 6)
# scintille piene, col bordo come il resto
spark = Image.new('RGBA', (1024, 1024)); d = ImageDraw.Draw(spark)
for x, y, r, c in ((48, 90, 30, 'FFE45A'), (462, 140, 24, 'FFFFFF'), (40, 330, 17, '7FF4FF'), (470, 380, 30, 'FFE45A'), (428, 46, 15, 'FFE45A')):
    star(d, x * 2, y * 2, r * 2, rgb(c) + (255,))
img.alpha_composite(outline(spark.resize((512, 512), Image.LANCZOS), 3))
clean(img).save(f'{HERE}/hero_vip.png', optimize=True)
