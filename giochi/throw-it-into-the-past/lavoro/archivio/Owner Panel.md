---
tags: [interfaccia]
---
# Owner Panel

Il pannello del creatore: 14 schede per OWNER, poche per gli aiutanti (ADMIN). Deve essere come nel video (utente, 29/12).

## Regole
- Tutto controllato dal server; chi non è OWNER o ADMIN non riceve i dati.
- ADMIN: solo messaggi, effetti, kick, freeze, go, bring nel proprio server.
- Azioni gravi con conferma.
- L'Owner ha tutto gratis e resta fuori dalle classifiche.
- Potenziamenti fino a 120 minuti (`Config.buffMinutes`). Massimi: x100 soldi, Forza, fortuna; x20 marchi e taglie (`Config.buffs`).

## Codice
- [OwnerPanel](../../src/client/OwnerPanel.luau) (`src/client/OwnerPanel.luau`)
- [Buffs](../../src/client/Buffs.luau) (`src/client/Buffs.luau`)
- [Owner](../../src/server/Owner.luau) (`src/server/Owner.luau`)
- [Staff](../../src/server/Staff.luau) (`src/server/Staff.luau`)
- [Buffs](../../src/server/Buffs.luau) (`src/server/Buffs.luau`)
- [Update](../../src/server/Update.luau) (`src/server/Update.luau`)

## Documenti
[lavoro/OWNER.md](../OWNER.md) · [lavoro/RIAVVIO.md](../RIAVVIO.md). "Il creatore" in DESIGN.md descrive il pannello vecchio a 4 voci.

Collegate: [[Interfaccia]] · [[Salvataggi e pubblicazione]] · [[Negozio e prodotti Robux]]
