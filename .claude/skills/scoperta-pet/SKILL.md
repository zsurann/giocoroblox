---
name: scoperta-pet
description: La scoperta del pet di Throw It Into The Past (schiusa, "1 su N", grado di rarità). Dove sta ogni pezzo e come filmarla nel simulatore in un foglio di fotogrammi. Usala per qualsiasi modifica o giudizio di regia su nascite, rivelazioni e contatore della rarità.
---

# Scoperta del pet

Da `giochi/throw-it-into-the-past`. Per la regia carica anche `roblox-cinematic-director`.

## Dove sta
| Pezzo | File e funzione |
| --- | --- |
| Ingresso dal lancio, prova senza lancio | `src/client/Cinematic.luau`: `play`, `preview(n)` |
| Palco, creatura, camera, festa | `Cinematic.luau`: `stage`, `newborn`, `buildStage`, `shoot` |
| Capsula, evoluzioni per grado, finto finale | `src/client/Capsule.luau` |
| Mondi e pavimento per grado | `src/client/World.luau` |
| Attrezzi di scena | `src/client/StageKit.luau`; rete: `Web.luau` |
| Scritte e contatore "1 IN N" | `src/client/TripHud.luau`: `start`, `arrive`, `twist`, `reveal` |
| Particelle, onde, coriandoli, scosse | `src/client/Effects.luau`; sfocatura `Lens.luau`, veli `Overlay.luau` |
| Gradi, durate, numeri del contatore | `src/shared/Rules.luau`: `grade`, `show`, `counter`, `stageTime`, `reveal`, `rank` |
| Tempi e colori | `src/shared/Config.luau`: `odds`, `show`, `reveals`, `revealsByMark` |

Grado (1-9, da `Config.odds`): 1, 100, 1k, 10k, 100k, 1M, 10M, 100M, 1B; decide contatore, colori e durata.
Scena (1-6, `rank`): in `preview` è `min(grado, 6)`; nel gioco è `max(taglia, segno)`. Dal 5 c'è il falso finale.

## Film

    lavoro/strumenti/film/scoperta.sh <uscita> <N> [N...] [--video] [--pc|--telefono]

Scrive `<uscita>/<pc|telefono>-<N>.jpg` (20 fotogrammi col secondo) e con `--video` l'mp4. Circa 3 min per N
(con `--video` molto di più). Un solo simulatore alla volta. Le cartelle `<uscita>/tmp.*` (log in `<N>/film.log`)
si possono buttare.

## Limiti del film (non giudicare da qui)
- Filma solo `preview`: corona dell'epoca 7 col suo pet, taglia Normal (niente `giant`), senza volo, viaggio,
  sfere, caduta finale e compagni di lancio. Gradi 7-9 usano la scena 6.
- Resa approssimata (three.js): particelle, Beam, Trail, luci e alone sono imitazioni; niente sfocatura o
  profondità di campo, ombre, contorno degli Highlight (solo la tinta), Billboard, texture delle particelle vere,
  riflessi e materiali di Roblox. Niente audio né tremolio dei controller. Fluidità e prestazioni non si vedono.

## Prove
`tests/headless/client/births-1`, `-2`, `-3`, `reveals`, `odds` (contatore); poi `scripts/lean check <quelle>`.

## Scritte 3D

`src/client/NameWorld.luau` riceve lo stesso tempo di `OddsWorld` da `Cinematic.stage`. Traduce con `Ui.translate` e compone nome, rarità e targa. Se manca un pezzo, disegna la scritta intera su quattro SurfaceGui. Il premio resta fuori dalla scena.

Dalla cartella del gioco, con Lune, bpy, Pillow, numpy e fontTools, esegui `python art/scoperta/lettere.py` e poi `python3 art/scoperta-build.py`. Le fonti sono `art/letter-sources.luau` e `src/lingue/Texts.csv`. Il primo comando genera `art/scoperta/out/letter.glb`, `lettere.json` e `src/shared/Letters.luau`. Il secondo monta `art/out/scena_letter.glb`, `ScenePieces` e la copia in `tests/assets`. Dopo un caricamento autorizzato aggiorna `letter` in `art/scoperta-assets.json` e ripeti il secondo comando. Licenze OFL in `.claude/licenses/`.

| Fascia | Entrata e luce |
| --- | --- |
| Comune | Caduta breve, giallo |
| Ambra, cristallo, taglie | Rimbalzo e riflesso del segno |
| Cosmico | Gradiente viola e quattro stelle |
| Paradosso | Rotazione oro, rosa e turchese, otto stelle |
| Eclissi o miliardo | Dalla capsula, oro e dodici stelle |

Per una variante aggiungi una riga a `STYLES`, selezionala in `Sign.tier` e aggiorna `body` per il colore. Prova `names` e `odds` anche con movimento ridotto.
