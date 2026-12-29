---
tags: [economia]
---
# Premi

Un tasto **GIFTS** con quattro schede (regali a tempo, 7 giorni, ruota, Season Pass), più missioni, sfide, eventi e codici. Chiesti il 29/12.

## Regole
- La finestra non si apre mai da sola.
- La ruota non si vende mai in Robux.
- La serie di 7 giorni perdona: saltare un giorno non azzera, due o più sì.
- Probabilità scritte su ruota e scrigno.
- 8 regali a 2, 5, 10, 15, 25, 35, 45, 60 minuti (`Config.gifts.play`).
- Scrigno: scia rara al 25%, sicura al 4° (`Config.gifts.chest`).
- Missioni: 3 al giorno, 2 lanci d'oro l'una (`Config.daily`). Eventi: ogni 12 minuti, durano 3 (`Config.eventTiming`).
- Season Pass: 10 tappe (`Config.season.tiers`).

## Codice
- [Gifts](../../src/client/Gifts.luau) (`src/client/Gifts.luau`)
- [Rules](../../src/shared/Rules.luau) (`src/shared/Rules.luau`)
- [Board](../../src/server/Board.luau) (`src/server/Board.luau`)
- [Codes](../../src/server/Codes.luau) (`src/server/Codes.luau`)
- [Guardian](../../src/client/Guardian.luau) (`src/client/Guardian.luau`)
- [Thirteen](../../src/client/Thirteen.luau) (`src/client/Thirteen.luau`)
- [Crack](../../src/client/Crack.luau) (`src/client/Crack.luau`)

## Documenti
[lavoro/PREMI.md](../PREMI.md) (più nuovo di DESIGN.md, "Ogni giorno") · [DESIGN.md](../../DESIGN.md), sezione "Eventi".

Collegate: [[Economia e Rebirth]] · [[Negozio e prodotti Robux]] · [[Interfaccia]]
