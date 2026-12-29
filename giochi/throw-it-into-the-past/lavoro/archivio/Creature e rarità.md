---
tags: [gioco]
---
# Creature e rarità

Ogni cattura è una creatura: la specie viene dall'epoca, il tesoro dal lancio. 16 tesori × 15 epoche = 240 (`Config.objects`, `Config.eras`).

## Regole
- Probabilità sempre visibili (pubblico giovane).
- L'animazione del numero "1 IN N" cresce con la rarità (utente).
- La prima cattura è almeno Crystal (`Config.firstMark`).
- Da 1 su 1.000 lo sa tutto il server (`Config.newsRarity`).
- Taglie (`Config.sizes`, pesi): Normal 74, Big 20, Huge 5, Colossal 1.
- Segni (`Config.marks`, pesi): Plain 900, Amber 80, Crystal 17, Cosmic 2,7, Paradox 0,3, Eclipse 0,03.
- Recinto: 4 posti gratis, massimo 24 (`Config.pen`). Solo lì le creature guadagnano.
- Nessuna creatura segue il giocatore (utente).
- Fusione: 5, 9, 14 copie (`Config.fuse`). Capsula: 20 ore (`Config.capsule`). Scambi: massimo 4 per lato (`Config.trade`).

## Codice
- [Rules](../../src/shared/Rules.luau) (`src/shared/Rules.luau`)
- [Pen](../../src/client/Pen.luau) (`src/client/Pen.luau`)
- [PenPanel](../../src/client/PenPanel.luau) (`src/client/PenPanel.luau`)
- [Book](../../src/client/Book.luau) (`src/client/Book.luau`)
- [Workshop](../../src/client/Workshop.luau) (`src/client/Workshop.luau`)
- [Voyage](../../src/client/Voyage.luau) (`src/client/Voyage.luau`)
- [Trade](../../src/server/Trade.luau) (`src/server/Trade.luau`)

## Documenti
[DESIGN.md](../../DESIGN.md), sezione "Creature e recinto", "Libro delle versioni", "Spedizioni", "Scambi".

Collegate: [[Rete e lancio]] · [[Epoche]] · [[Economia e Rebirth]] · [[Animazioni e scene]]
