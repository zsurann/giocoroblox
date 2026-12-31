"""Scarica in $CAMPIONI (predefinito ./campioni) i pacchetti CC0 di OpenGameArt usati dalle banche. Serve bsdtar."""
import os, shutil
import re, subprocess, pathlib, json, zipfile
slugs="""100-cc0-sfx 100-cc0-sfx-2 80-cc0-rpg-sfx 51-ui-sound-effects-buttons-switches-and-clicks ui-sounds interface-sounds swishes-sound-pack 100-cc0-metal-and-wood-sfx 75-cc0-breaking-falling-hit-sfx ambient-bird-sounds ticking-clock 25-cc0-bang-firework-sfx 40-cc0-water-splash-slime-sfx 30-cc0-sfx-loops impact heartbeat-single-sound 35-wooden-crackshitsdestructions magic-spell-sfx""".split()
out=pathlib.Path(os.environ.get("CAMPIONI","campioni"))
meta={}
for s in slugs:
    p=subprocess.run(["curl","-s","-m","40",f"https://opengameart.org/content/{s}"],capture_output=True,text=True).stdout
    main=p.split("field-name-field-art-files",1)[-1]
    urls=[u for u in re.findall(r"""https://opengameart\.org/sites/default/files/[^'"\s<>]+\.(?:zip|ogg|wav|mp3|flac|7z|rar)""",main)]
    urls=list(dict.fromkeys(urls))[:12]
    lic=re.findall(r"""license-name['"]>([^<]*)""",p)
    who=re.findall(r'class="username"[^>]*>([^<]*)<',p)
    meta[s]=dict(lic=lic,author=who[:1],urls=urls,url=f"https://opengameart.org/content/{s}")
    d=out/s; d.mkdir(parents=True,exist_ok=True)
    if "CC0" not in lic: print("NO CC0",s,lic); continue
    for u in urls:
        f=d/u.split("/")[-1]
        subprocess.run(["curl","-s","-m","90","-o",str(f),u])
        if f.suffix==".zip":
            try: zipfile.ZipFile(f).extractall(d/f.stem)
            except Exception as e: print(s,e)
    print(s,lic,who[:1],[u.split("/")[-1] for u in urls])
for z in out.rglob("*.7z"):
    subprocess.run(["bsdtar","-xf",z.name],cwd=z.parent,check=True)
# il solo campione di SFXMint usato (SFXMINT.md), già nel repo
shutil.copy(pathlib.Path(__file__).parent/"sfxmint"/"rope-tension-08.wav", out)
json.dump(meta,open(out/"meta.json","w"),indent=1)
