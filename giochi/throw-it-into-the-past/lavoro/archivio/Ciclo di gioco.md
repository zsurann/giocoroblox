---
tags: [gioco]
---
# Ciclo di gioco

Mi alleno con la clessidra gigante, lancio la rete nel tempo, catturo una creatura, lei guadagna nel recinto, compro e vado più lontano.

## Regole
- Il divertimento parte entro 60 secondi, senza menu iniziali.
- Il server decide tutto; il telefono manda solo le scelte.
- PC, tablet, telefono e console alla pari (utente).
- Minimo di qualità: il gioco di riferimento *Throw An Egg Into Space*, mai copiato (utente).
- Si lancia senza sapere dove si arriverà.
- Un giro di clessidra ogni 2 secondi (`Config.training.flip`). PERFECT dall'87% della barra (`Config.bar.perfect`).

## Codice
- [init.server](../../src/server/init.server.luau) (`src/server/init.server.luau`)
- [init](../../src/client/init.client.luau) (`src/client/init.client.luau`)
- [Training](../../src/client/Training.luau) (`src/client/Training.luau`)
- [Aim](../../src/client/Aim.luau) (`src/client/Aim.luau`)
- [PowerBar](../../src/client/PowerBar.luau) (`src/client/PowerBar.luau`)
- [Tutorial](../../src/client/Tutorial.luau) (`src/client/Tutorial.luau`)
- [Rules](../../src/shared/Rules.luau) (`src/shared/Rules.luau`)

## Documenti
[DESIGN.md](../../DESIGN.md), sezione "Regole" e "Clessidra, Forza e lancio al buio".

Collegate: [[Rete e lancio]] · [[Creature e rarità]] · [[Economia e Rebirth]] · [[Interfaccia]]
