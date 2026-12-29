---
tags: [tecnica]
---
# Prove

Come si controlla che il gioco funzioni.

## Regole
- Prima di ogni commit: `scripts/lean check` (o `scripts/check.sh giochi/throw-it-into-the-past`).
- Logica pura: `tests/*.luau`. Partita simulata a 2 giocatori: `tests/headless/`.
- Motore vero, dopo la pubblicazione: `tests/engine/run.sh`.
- Il simulatore non misura grafica, fisica, tocco né fluidità: provare dal telefono e da Studio.

## Codice
- [scripts/check.sh](../../../../scripts/check.sh)
- [scripts/lean](../../../../scripts/lean)
- [tests/rules.luau](../../tests/rules.luau)
- [tests/lingue.luau](../../tests/lingue.luau)
- [tests/headless](../../tests/headless)
- [tests/engine/run.sh](../../tests/engine/run.sh)

## Documenti
[CLAUDE.md](../../../../CLAUDE.md) (comandi).

Collegate: [[Salvataggi e pubblicazione]] · [[Da fare]] · [[Interfaccia]]
