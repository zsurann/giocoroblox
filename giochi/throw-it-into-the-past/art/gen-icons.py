#!/usr/bin/env python3
"""Genera src/shared/IconPack.luau dai PNG originali del Free Icon Pack v3.1.

Le icone sono quelle del pack, senza rigenerazioni: si prendono i file 64px
(64px/64w) cosi' come sono, si codificano in Base64 e si includono nel gioco.
A runtime Icons.luau le decodifica in EditableImage: niente upload, niente
asset ID. Per cambiare un'icona si cambia la mappa qui sotto e si rilancia:
python3 art/gen-icons.py "Free Icon Pack v3.1 _Basic_.zip"
"""
import base64
from pathlib import Path, PurePosixPath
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
    out_path = Path(__file__).resolve().parents[1] / "src/shared/IconPack.luau"
    entries = []
    with zipfile.ZipFile(sys.argv[1]) as pack:
        files = {}
        for member in pack.namelist():
            path = PurePosixPath(member)
            if path.parent.name not in ("64px", "64w") or {"animal", "social"}.intersection(member.lower().split("/")):
                continue
            files.setdefault(path.name, []).append(member)
        for icon, name in sorted(MAPPING.items()):
            # La zampa dei pet resta invariata. Le altre icone hanno il contorno scuro.
            variant = "" if icon == "icon_pets" else " Outline"
            filename = f"{name}{variant} 64px.png"
            paths = files.get(filename, [])
            if len(paths) != 1:
                sys.exit(f"{icon}: atteso un solo {filename}, trovati {paths}")
            encoded = base64.b64encode(pack.read(paths[0])).decode("ascii")
            entries.append(f'\t\t["{icon}"] = "{encoded}",')
    with open(out_path, "w") as handle:
        handle.write("--!strict\n")
        handle.write("-- I PNG originali del Free Icon Pack v3.1 di @gvesster, codificati in Base64.\n")
        handle.write("-- Generato da art/gen-icons.py: NON modificare a mano.\n")
        handle.write("-- Chiavi: i nomi icon_* usati dalla UI. Valori: PNG 64px intatti.\n\n")
        handle.write("local IconPack = {\n")
        handle.write("\tdata = {\n")
        handle.write("\n".join(entries))
        handle.write("\n\t},\n}\n\n")
        handle.write("function IconPack.has(name: string): boolean\n")
        handle.write("\treturn IconPack.data[name] ~= nil\n")
        handle.write("end\n\n")
        handle.write("function IconPack.encoded(name: string): string?\n")
        handle.write("\treturn IconPack.data[name]\n")
        handle.write("end\n\n")
        handle.write("return IconPack\n")
    print(f"scritte {len(entries)} icone in {out_path}")


if __name__ == "__main__":
    main()
