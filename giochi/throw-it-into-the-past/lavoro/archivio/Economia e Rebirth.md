---
tags: [economia]
---
# Economia e Rebirth

Soldi e Forza, cosa si compra con i soldi del gioco, rinascite e Paradosso.

## Regole
- La rinascita azzera soldi, Forza, clessidra, rete, museo, recinto e scie comprate; restano tra l'altro Libro delle versioni, stelle di Maestria e acquisti.
- I moltiplicatori dell'Owner non cambiano i salvataggi.
- Rinascita: 36 scoperte, poi +12 ogni volta; +100% soldi, +50% sabbia (`Config.rebirth`).
- Paradosso: dopo 10 rinascite, poi ogni 5; +900% soldi, +200% sabbia (`Config.paradox`).
- 12 clessidre (`Config.hourglasses`), 11 scie, di cui una gratis (`Config.styles.trail`).
- Da spenti: fino a 8 ore al 50% (`Config.offline`).
- Ritmo controllato da `tests/pacing.luau`: rifarlo dopo ogni modifica ai numeri.

## Codice
- [Config](../../src/shared/Config.luau) (`src/shared/Config.luau`)
- [Rules](../../src/shared/Rules.luau) (`src/shared/Rules.luau`)
- [EconomyMath](../../src/shared/EconomyMath.luau) (`src/shared/EconomyMath.luau`)
- [Stalls](../../src/client/Stalls.luau) (`src/client/Stalls.luau`)
- [Tree](../../src/client/Tree.luau) (`src/client/Tree.luau`)
- [Paradox](../../src/client/Paradox.luau) (`src/client/Paradox.luau`)

## Documenti
[DESIGN.md](../../DESIGN.md), sezione "Rinascita", "Paradosso"; prove di ritmo [tests/pacing.luau](../../tests/pacing.luau).

Collegate: [[Ciclo di gioco]] · [[Premi]] · [[Negozio e prodotti Robux]] · [[Salvataggi e pubblicazione]]
