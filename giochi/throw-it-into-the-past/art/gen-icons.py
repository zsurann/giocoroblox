#!/usr/bin/env python3
"""Genera il foglio trasparente da 1024 px e stampa gli indici per Icons.luau.
Richiede ImageMagick 7. Usa i PNG 256px del Free Icon Pack v3.1 di @gvesster.
Dopo una modifica del foglio serve il nuovo ID Image di Roblox.
"""
from pathlib import Path, PurePosixPath
from tempfile import TemporaryDirectory
import subprocess
import sys
import zipfile

# Nome icon_* usato dalla UI -> nome del file nel pack (senza dimensione/suffisso).
# Preferiti: varianti "1st" colorate; dove il pack non ha una variante neutra
# si usa la colorazione piu' adatta al contesto (cash 1/2/3 crescenti, ecc.).
MAPPING = {
    "icon_auto": "Auto Open 1st",
    "icon_bag": "Backpack 1st",
    "icon_bolt": "Lighting 1st",
    "icon_book": "Blue Book 1st",
    "icon_capsule": "Egg 1st",
    "icon_cash": "Golden Cash 1st",
    "icon_cash_1": "Blue Cash 1st",
    "icon_cash_2": "Green Cash 1st",
    "icon_cash_3": "Red Cash 1st",
    "icon_check": "Checkmark 1st",
    "icon_clock": "Clock 1st",
    "icon_codes": "Codes 1st",
    "icon_comet": "Golden Planet 1st",
    "icon_companion": "Full Body 1st",
    "icon_crown": "Crown 1st",
    "icon_fire": "Fire",
    "icon_forge": "Hammer 1st",
    "icon_friends": "Friend 1st",
    "icon_gem": "Golden Diamond 1st",
    "icon_gift": "Red Gift 1st",
    "icon_golden": "Golden Coin 1st",
    "icon_heart": "Heart 1st",
    "icon_infinity": "Aura 1st",
    "icon_lift": "Torch 1st",
    "icon_lock": "Lock 1st",
    "icon_luck": "Clover 1st",
    "icon_medal_1": "Golden Medal 1st",
    "icon_medal_2": "Silver Medal 1st",
    "icon_medal_3": "Bronze Medal 1st",
    "icon_menu": "Stats 1st",
    "icon_missions": "Scroll 1st",
    "icon_museum": "Blue House 1st",
    "icon_owner": "Crown 1st",
    "icon_paradox": "Purple Magical Teleport 1st",
    "icon_pets": "Paw 1st",
    "icon_potion_cash": "Yellow Potion 1st",
    "icon_potion_luck": "Green Potion 1st",
    "icon_power": "Arm 1st",
    "icon_reach": "Golden Target 1st",
    "icon_rebirth": "Rebirth 1st",
    "icon_rocket": "Rocket 1st",
    "icon_season": "Calendar 1st",
    "icon_settings": "Settings 1 1st",
    "icon_shop": "Golden Shopping Cart 1st",
    "icon_sprout": "Wheat 1st",
    "icon_star": "Golden Star 1st",
    "icon_statue": "Shield 1st",
    "icon_stop": "X 1st",
    "icon_style": "Blue Pencil 1st",
    "icon_target": "Target 1st",
    "icon_top": "Golden Trophy 1st",
    "icon_trade": "Trade 1st",
    "icon_trail": "Blue Trail 1st",
    "icon_train": "Golden Clock 1st",
    "icon_train_car": "Wheel 1st",
    "icon_tree": "Leaf 1st",
    "icon_vase": "Chest 1st",
    "icon_vip": "VIP 1st",
    "icon_visitor": "Player 1st",
    "icon_voyage": "Balloon 1st",
    "icon_way": "Location Pin 1st",
    "icon_world_luck": "Lucky Block 1st",
    "icon_close": "Close Button 1st",
    "icon_plus": "Plus 1st",
    "icon_minus": "Minus 1st",
    "icon_alert": "Exclamation Mark 1st",
    "icon_next": "Skip 1st",
    "icon_up": "Green Upgrade 1st",
    "icon_shard": "Blue Diamond 1st",
    "icon_music_on": "Music ON 1st",
    "icon_music_off": "Music OFF 1st",
    "icon_sound_on": "Sound ON",
    "icon_sound_off": "Sound OFF",
}


def main():
    if len(sys.argv) != 2:
        sys.exit("Uso: python3 art/gen-icons.py file.zip")
    names = sorted(set(MAPPING.values()))
    if len(names) > 81:
        sys.exit("Il foglio 9x9 non ha abbastanza celle")
    out = Path(__file__).resolve().parent / "ui-atlas.png"
    with zipfile.ZipFile(sys.argv[1]) as pack, TemporaryDirectory() as work:
        sources = []
        for i, name in enumerate(names):
            paths = [p for p in pack.namelist()
                     if PurePosixPath(p).name == f"{name} 256px.png"
                     and not {"animal","social"}.intersection(p.lower().split("/"))]
            if len(paths) != 1:
                sys.exit(f"Icona non univoca: {name}")
            source = Path(work) / f"{i:02}.png"
            source.write_bytes(pack.read(paths[0]))
            sources.append(source)
        sheet = Path(work) / "sheet.png"
        subprocess.run(["magick", "montage", *sources, "-background", "none", "-tile", "9x9",
                        "-geometry", "108x108+2+2", "-gravity", "center", f"PNG32:{sheet}"], check=True)
        subprocess.run(["magick", sheet, "-background", "none", "-gravity", "northwest",
                        "-extent", "1024x1024", f"PNG32:{out}"], check=True)
    for key, name in sorted(MAPPING.items()):
        print(f"\t{key} = {names.index(name)},")


if __name__ == "__main__":
    main()
