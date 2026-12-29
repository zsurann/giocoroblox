---
tags: [tecnica]
---
# Salvataggi e pubblicazione

Dati dei giocatori (ProfileStore) e come il gioco arriva su Roblox.

## Regole
- Finita una modifica: pubblicare e unire su GitHub senza chiedere (utente), solo a prove passate.
- Serve ogni volta un sì: prodotti Robux, DataStore reali, caricare asset (eccezioni già date in RIPRESA.md).
- Ogni push su `main` pubblica la beta privata; si controlla con `scripts/lean beta`. La CI salta le simulazioni.
- Salvataggio ogni 10 secondi (`Config.autosave`); nome che finisce con `_2` (`Config.saves`: cambiarlo azzera tutti).
- Massimo 6 giocatori per server (`Config.maxPlayers`).
- Questionario sui contenuti: solo alla fine, prima di rendere pubblico (utente).
- **Non tornare a versioni precedenti** dopo le nuove epoche: il codice vecchio legge male i salvataggi.

## Codice
- [init.server](../../src/server/init.server.luau) (`src/server/init.server.luau`)
- [Ledger](../../src/server/Ledger.luau) (`src/server/Ledger.luau`)
- [Update](../../src/server/Update.luau) (`src/server/Update.luau`)
- [Net](../../src/shared/Net.luau) (`src/shared/Net.luau`)

## Documenti
[lavoro/RIPRESA.md](../RIPRESA.md) · [lavoro/RIAVVIO.md](../RIAVVIO.md) · [default.project.json](../../default.project.json) · [CLAUDE.md](../../../../CLAUDE.md)

Collegate: [[Prove]] · [[Negozio e prodotti Robux]] · [[Owner Panel]] · [[Da fare]]
