#!/usr/bin/env python3
"""Crea l'atlante da Time-Museum-Icons.zip con ImageMagick 7.

Uso: python3 art/gen-icons.py Time-Museum-Icons.zip
Gli indici stampati e il nuovo ID Image devono cambiare insieme in Icons.luau.
"""
import csv
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

ART = Path(__file__).resolve().parent


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    with (ART / "ui-icons.csv").open(newline="", encoding="utf-8") as file:
        rows = list(csv.DictReader(file))
    mapping = {row["UI"]: row["SVG slug"] for row in rows}
    keys = set(re.findall(r"(icon_\w+)\s*=\s*\d+", (ART.parent / "src/client/Icons.luau").read_text()))
    if len(mapping) != len(rows) or mapping.keys() != keys:
        sys.exit("Chiavi mancanti, duplicate o sconosciute nel CSV")
    names = sorted(set(mapping.values()))
    if len(names) > 81:
        sys.exit("Il foglio 9x9 non ha abbastanza celle")
    with ZipFile(sys.argv[1]) as pack, TemporaryDirectory() as work:
        sources = []
        for i, name in enumerate(names):
            source = Path(work) / f"{i:02}.png"
            source.write_bytes(pack.read(f"Gold/smooth/512/{name}.png"))
            sources.append(source)
        sheet = Path(work) / "sheet.png"
        subprocess.run(["magick", "montage", *sources, "-background", "none", "-tile", "9x9",
                        "-geometry", "108x108+2+2", "-gravity", "center", f"PNG32:{sheet}"], check=True)
        subprocess.run(["magick", sheet, "-background", "none", "-gravity", "northwest",
                        "-extent", "1024x1024", "-strip", f"PNG32:{ART / 'ui-atlas.png'}"], check=True)
    for key, name in sorted(mapping.items()):
        print(f"\t{key} = {names.index(name)},")


if __name__ == "__main__":
    main()
