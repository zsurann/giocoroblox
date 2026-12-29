---
tags: [gioco]
---
# Rete e lancio

La Rete del Tempo: si lancia sempre una rete (non più un oggetto). Gli oggetti sono i tesori che la creatura porta con sé. Chiesta il 29/12.

## Regole
- Cosa si prenderà è un segreto fino allo scoppio della rete (utente). Il server non lo manda al telefono.
- Ombra uguale per tutte prima della rivelazione: mai nome, colore o rarità prima.
- Doppioni brevi, tasto SALTA, rispetto di "riduci movimento".
- La Sacca del Tempo è diventata la rete: ogni livello pesca un tesoro in più.
- Posti per lancio: fino a 5 (`Config.hands.most`); il 2° e il 3° costano soldi del gioco (`Config.hands.prices`).

## Codice
- [Web](../../src/client/Web.luau) (`src/client/Web.luau`)
- [Aim](../../src/client/Aim.luau) (`src/client/Aim.luau`)
- [Trip](../../src/client/Trip.luau) (`src/client/Trip.luau`)
- [TripHud](../../src/client/TripHud.luau) (`src/client/TripHud.luau`)
- [Present](../../src/client/Present.luau) (`src/client/Present.luau`)
- [Reveals](../../src/client/Reveals.luau) (`src/client/Reveals.luau`)
- [Births](../../src/client/Births.luau) (`src/client/Births.luau`)
- [BagPanel](../../src/client/BagPanel.luau) (`src/client/BagPanel.luau`)

## Documenti
[lavoro/RETE.md](../RETE.md) (vale più di DESIGN.md dove parlano di Sacca o di oggetto lanciato).

Collegate: [[Ciclo di gioco]] · [[Epoche]] · [[Creature e rarità]] · [[Animazioni e scene]]
