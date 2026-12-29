---
tags: [gioco]
---
# Epoche

Una sola linea del tempo, dalla più antica al futuro (`Config.eras`): Big Bang, Lava, Dino, Ice, Atlantis, Pharaoh, Viking, Castle, Samurai, Pirate, Grandpa, poi il presente, Neon, Robot, Mars, End of Time.

## Regole
- Più Forza = più vicino a oggi, poi oltre. Un lancio solo, niente secondo portale.
- 15 epoche, le prime 11 sono il passato (`Config.past`).
- Prima di attraversare il presente la prima volta, dopo c'è scritto **???** (nessun nome futuro).
- Nessuno perde un'epoca già raggiunta quando cambiano i salvataggi.
- 3 tappe per epoca (`Config.stages`), +4% fortuna l'una (`Config.stageLuck`).
- Forza per finire l'ultima: 7e12; si parte da 15 (`Config.force`).
- Si possono visitare a piedi le epoche; 5 schegge per epoca, 60 secondi di guadagno l'una (`Config.shard`).

## Codice
- [Config](../../src/shared/Config.luau) (`src/shared/Config.luau`)
- [Rules](../../src/shared/Rules.luau) (`src/shared/Rules.luau`)
- [Lands](../../src/shared/Lands.luau) (`src/shared/Lands.luau`)
- [Visit](../../src/client/Visit.luau) (`src/client/Visit.luau`)
- [Brake](../../src/client/Brake.luau) (`src/client/Brake.luau`)
- [Train](../../src/client/Train.luau) (`src/client/Train.luau`)

## Documenti
[lavoro/RETE.md](../RETE.md) · [DESIGN.md](../../DESIGN.md), sezione "Epoche a piedi (W2)". La sezione "Il Futuro (E4)" di DESIGN.md è **superata**.

Collegate: [[Rete e lancio]] · [[Creature e rarità]] · [[Mappa viva]] · [[Salvataggi e pubblicazione]]
