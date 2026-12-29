---
name: pet-blender
description: Creare o rifare il modello 3D e le animazioni di un pet di Throw It Into The Past in Blender via Python (chibi con occhioni, contorno scuro, texture cotta), pronto per Roblox. Usala per qualsiasi compito sui pet, sui loro modelli, texture o animazioni.
---

# Pet in Blender: un file corto, 2 o 3 giri d'occhio

Da `giochi/throw-it-into-the-past`. Tutto il motore e' in `art/pets/`: scrivi SOLO `art/pets/<id>.py`
(`id` di `Config.pals`). Non modificare `lib.py`, `parts.py`, `rigs.py`, `make.py` se altri lavorano in parallelo:
una forma che manca si definisce nel file del pet. Esempi approvati da copiare: `dragonet.py`, `mammoth.py`.

## Procedura
1. Guarda il modello vecchio (`grep -n "pal_<id>" -A25 art/friends.mjs art/friends2.mjs`): specie, palette,
   oggetti, ingombro. Lo stile di riferimento e' `dragonet` (approvato dall'utente).
2. Scrivi `art/pets/<id>.py` (vedi sotto).
3. `python3 art/pets/make.py <id> forma` (20-40 s), guarda `foglio.png` con Read, correggi. Ripeti 2-3 volte.
4. `python3 art/pets/make.py <id> tutto` (80-100 s): texture vera, foglio completo, controlli, GLB, JSON.
   Guarda il foglio; finche' stampa `ERRORI` non scrive i file.
5. `python3 art/pets/make.py <id> gif` (100 s) solo per mostrare il movimento all'utente.

Uscita in `$PET_OUT/<id>/` (senza `PET_OUT`: `scratchpad/pet/out`; imposta la variabile sulla tua scratchpad).
Serve un Python con `bpy numpy pillow`: se `make.py` dice che manca, `python3 -m venv DIR && DIR/bin/pip install bpy numpy pillow`
e `export PET_PY=DIR/bin/python`. Comandi lunghi o macchina carica: in background.

## Un pet minimo (provato)
```python
"""Orsetto seduto."""
from lib import Blob, curve, ell, rgb
from parts import cheeks, ear, eyes, flat, hide_lids, mouth, nostrils, paw, spot, tail

OSSATURA = "bipede_ali"          # seduto su due zampe: le ali si possono omettere
# MOSSE = {"velocita": 1.0, "ampiezza": 1.0, "peso": 1.0}
skin = flat(rgb("FF9A3C"))

def pezzi():
    head = ell((0, 2.1, 0.1), (1.15, 0.98, 0.95)).add(ell((0, 1.75, 0.9), (0.5, 0.33, 0.42)), 0.2)

    def head_paint(P, N):
        col = spot(skin(P, N), P, (0, 1.68), 0.5, 0.3, rgb("FFF1C4"), front=0.7)   # muso
        col = cheeks(col, P, 0.75, 1.8)
        col = nostrils(col, P, 0.1, 1.87)
        return mouth(col, P, 1.66, w=0.22, depth=0.15)

    occhi, palpebre = eyes(head, 0.5, 2.22, head_paint)
    testa = [Blob(head, head_paint, 1200, uv=1.4, front=True)] + occhi
    testa += [ear("tondo", d, (d * 0.8, 2.75, -0.1), skin, size=0.7) for d in (-1, 1)]
    return {
        "corpo": {"pivot": (0, 0.55, -0.05), "blobs": [Blob(ell((0, 0.75, -0.1), (0.75, 0.75, 0.65)), skin, 600)]},
        "testa": {"pivot": (0, 1.35, 0.05), "blobs": testa},
        "palpebre": {"pivot": (0, 2.22, 0.8), "blobs": palpebre, "hide": hide_lids(palpebre, head)},
        "coda": {"pivot": (0, 0.55, -0.6), "blobs": [tail(curve((0, 0.5, -0.6), (0, 0.4, -1.1), (0, 0.8, -1.2)), 0.25, 0.15, skin)]},
        "zampaS": {"pivot": (-0.56, 0.45, -0.05), "blobs": paw(-1, skin)},
        "zampaD": {"pivot": (0.56, 0.45, -0.05), "blobs": paw(1, skin)},
    }
```
Coordinate: X destra, Y su, +Z avanti, base a 0, altezza circa 3.35. `d` = -1 lato S (sinistro), +1 lato D.
Ogni pezzo: `pivot` = la giuntura attorno a cui ruota, `blobs`; opzionali `parent` (default: corpo; palpebre ed
extra: testa), `neon: True`, `vola: True` (staccato apposta: aureole, pianetini; salta il controllo dei buchi).

## Forme di base (`lib.py`)
- `ell(c, r, axes)`, `chain(punti, raggi)` (tubo), `plate(origine, frame(avanti, su), poligono2D, spessore)`,
  `curve(a, b, c, n)`; `forma.add(altra, k)` = unione morbida (k = raggio di raccordo); `forma.floor(0)` = suola piatta.
- `Blob(forma, colore(P, N), triangoli, line=0.04, uv=1.0, h=0.028, ao=True, shade=True, front=False)`:
  `line=0` senza contorno (dettagli piccoli), `h` piccolo (0.012-0.022) per le cose sottili, `front=True` solo
  sulla testa (bocca senza cuciture).
- Colori: `rgb("RRGGBB")`, `mix(c0, c1, t)`, `soft(bordo, x, sfumo)`; `P` = punti (n,3), `N` = normali.

## Pezzi pronti (`parts.py`)
| funzione | cosa |
|---|---|
| `eyes(head, x, y, head_paint, rx, ry, start_z, iris=("3B1C8C","A24BFF"))` -> `(occhi, palpebre)`; `hide_lids(palpebre, head)` | occhioni lucidi e palpebre |
| `cheeks(col,P,x,y)`, `nostrils(col,P,x,y)`, `mouth(col,P,y,w,depth,fang)`, `spot(col,P,(x,y),rx,ry,colore,front=)` | faccia dipinta |
| `flat(c)`, `fade(c0,c1,a,b)`, `rings(c0,c1,passo,asse)` | colori |
| `paw(d,skin,x,z)` seduto; `leg(d,z,skin,x,top,r)` colonna; `arm(d,skin,spalla,gomito,mano)`; `claws(punti)` | zampe e braccia |
| `Tube(percorso,raggi,paint,sides)`, `Slab(origine,frame(avanti,su),contorno,spessore,paint)` | mesh esatte, punte nette |
| `horn(a,b,c,r)`, `spike(base,punta,r)`, `ear("punta"\|"tondo"\|"pinna",d,radice,skin,size=)` | corna, punte, orecchie |
| `tail(percorso,r0,r1,paint)`, `spade(punta)`, `tuft(centro,r,colore)` | code e ciuffi |
| `wing(d,radice,skin,colore,punta,size,sweep)`, `feathers(d,radice,colore,punta)`, `fin(radice,avanti,su,contorno,colore,punta)` | ali e pinne |
| `spiral(centro,r,giri,axis=)`, `crystal(base,punta,r,colore)`, `glow(forma,colore)` | riccioli, cristalli, luci (in un pezzo `neon`) |

Becco: due `Blob` di `chain` (sopra e sotto) nella testa, gialli; niente `mouth`.

## Ossature (`rigs.py`): pezzi fissi, animazioni gia' tarate
`idle`, `passo`, `felice` per tutti; `volo` per chi vola. Si puo' omettere ogni pezzo tranne `corpo`; massimo 9;
`extra` e' libero (proboscide, antenna, cappello, ciuffo).

| ossatura | pezzi (oltre a corpo testa palpebre extra) | passo | per |
|---|---|---|---|
| `bipede_ali` | alaS alaD coda zampaS zampaD (no extra) | saltello | draghetto, seduti |
| `quadrupede` | coda zampaAS zampaAD zampaPS zampaPD | passo o `balzo` | mammoth, kitsune, hologato, boltpup, salamander, ticktock |
| `uccello` | alaS alaD coda zampaS zampaD | saltello | parrot, raven, eternal |
| `insetto` | alaS alaD zampaS zampaD (ogni pezzo = tutte le zampe di un lato) | zampettio | scarab |
| `galleggiante` | pinnaS pinnaD coda | nuoto | nebula, seahorse |
| `corsa` | braccioS braccioD coda zampaS zampaD | corsa | raptor |
| `umanoide` | braccioS braccioD zampaS zampaD | dondolio | martian |

`MOSSE`: `velocita`, `ampiezza`, `peso` (schiacciamento: bestie grosse 1.4), `andatura: "balzo"`,
`coda: "x"` (coda che batte in verticale, balena), `extra` (quanto si muove, negativo = al contrario).
Grandi e calmi: `velocita 0.85, peso 1.4`. Piccoli e vispi: `velocita 1.2, peso 0.8`.

## Che cosa rende bello un pet
- **Testa enorme** (circa meta' altezza), corpo piccolo, zampe tonde. Tutto morbido, niente spigoli.
- **Silhouette riconoscibile in nero**: qualcosa sporge (ali, orecchie, coda in alto) e si vede DI FRONTE.
- **Faccia**: occhioni grandi e bassi sulla testa, ben separati, guance rosa, muso corto, bocca che sorride.
- **Colori saturi e chiari** (mai grigi o spenti); un colore dominante, uno di contrasto, pancia chiara, un accento.
- **Un tratto unico per ciascuno** (ali magenta, ciuffo di neve coi cristalli): 15 pet, 15 idee diverse.
- Retro e fianco non devono essere una palla liscia: macchie, punte, coda.
- Niente copie di personaggi esistenti.

Idee dal vecchio modello: ticktock orologio sulla pancia e orecchie tonde; parrot cappello da pirata (`extra`);
raven elmo vichingo; scarab elitre blu e oro; raptor cresta arancio; nebula balena con stelle luminose;
kitsune molte code; seahorse ricciolo e pinne; salamander fiamma sulla coda (`neon`); hologato e boltpup parti
al neon; martian antenne; eternal cigno del tempo, aureola (`neon`, `vola`).

## Errori gia' fatti
- Unghie, punte e ciuffi che galleggiano: devono NASCERE dentro la forma che li regge (radice affondata).
  `make.py` da' errore "un elemento e' staccato" per ogni isola che non tocca il resto del pezzo (esclusi `extra`, `palpebre` e i pezzi `vola`); non in `forma`.
- Punte e bordi sottili squadrati o frastagliati: non fare forme sottili con `Blob` (la decimazione li rovina);
  usa `Tube` (corna, zanne, unghie) e `Slab` (ali, pinne, frecce: contorno netto e simmetrico) di `parts.py`.
- Occhi a cupola separata: tagliati dal muso e palpebre a bozzi. Usa `eyes` (seguono la testa).
- Orecchie dello stesso colore e forma delle ali: sembrano un secondo paio. Piccole e color pelle.
- Ali e code nascoste dietro la testa: portale in alto o di lato, controlla "davanti".
- Punta della coda tonda = un sasso. Punte nette (freccia, ciuffo).
- "non e' attaccato" / "buco": il pezzo deve AFFONDARE nel corpo (radice dentro) e il perno stare sulla giuntura.
- "le palpebre non si nascondono": occhi piu' piccoli o piu' avanti, o testa piu' profonda.
- Misure fuori 10%: scala ali, coda, orecchie (il vecchio e' in `art/pets/vecchie_misure.json`). Il `seat` di
  Config e' dove poggia il reperto: la cima della testa deve restare li' intorno.
- Troppi triangoli: togline alla testa o ai volumi grandi (il contorno li raddoppia).

## Tetti di Roblox (li controlla `make.py`)
10.000 triangoli in tutto, 9 pezzi, `_far` 1 pezzo da 1.200 triangoli, una texture 1024x1024 (`atlas.png`
piu' `atlas_grigio.png` per le materie rare), `DoubleSided` spento (il contorno e' geometria), pet che guarda +Z,
base a zero, misura del modello vecchio entro il 10%.

## Regola dell'utente
Piu' e' raro, piu' e' grande (da 1x a circa 3x), sempre con effetto wow: muso e contorno puliti anche a 3x
(guarda l'ultima fascia del foglio), camminata con peso. La grandezza la mette il gioco, non il modello.

## Formato dei file (per chi li monta in `src/`)
`<id>.glb`: un nodo per pezzo, `translation` = perno. `<id>_far.glb`: nodo `far`. `info.json`: `ossatura`,
`pezzi.<nome>.{perno,centro,misure,tri,neon}`, `ingombro`, `far`, `animazioni`. `<id>_anim.json`:
`anims.<nome>.{frames,loop,pieces.<pezzo>[fotogramma]=[x,y,z,rx,ry,rz]}` a 30 fps,
`pezzo.CFrame = CFrame.new(x,y,z) * CFrame.fromEulerAnglesXYZ(rad...) * riposo` (gerarchia gia' risolta; con la
scala si moltiplica solo la posizione). Palpebre a riposo: nascoste nella testa. Tinta rara: `SurfaceAppearance`
con `ColorMap` grigio e `Color` (`MeshPart.Color` non tinge `TextureID`; da provare in Studio).
