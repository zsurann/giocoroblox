---
name: risparmio
description: Lavorare su Throw It Into The Past con meno token possibili. Usala all'inizio di ogni compito sul gioco, prima di aprire file, lanciare prove o leggere log.
---

# Meno token, stesse prove

Costa ciò che entra nel contesto, e si ripaga a ogni messaggio. Mai però saltare una prova o un dettaglio decisivo.

## Orientarsi

1. `scripts/lean map`: tutti i moduli, una riga ciascuno. `scripts/lean map Rules`: le funzioni con il numero di riga.
2. `sed -n A,Bp` o Read con offset e limit solo sul pezzo che serve; `rg -n -m 8` per gli usi. File interi solo sotto le 200 righe.
3. `scripts/lean doc`: i titoli di DESIGN.md. `scripts/lean doc recinto`: solo quella sezione.
4. Punto di ripartenza: `lavoro/RIPRESA.md`. La storia vecchia sta in `lavoro/STORIA.md`: aprirla solo se serve.
5. Mai aprire per intero `Texts.csv`, `lingue/tradotte/*.json`, `art/`, `lavoro/`: si interrogano con `jq` o Python.

## Lavorare

- Una sola skill `roblox-*`, quella del compito; dei suoi `references/` solo la pagina utile.
- Comandi indipendenti nella stessa chiamata. Modifiche mirate, mai riscrivere un file intero.
- Uscite lunghe su file, poi `tail` o `grep` degli errori. Niente riletture di ciò che è appena stato scritto.
- Foto: una sola, quella della schermata toccata.
- Lavoro ripetitivo (traduzioni, rinomine, conteggi): uno script, non il modello.
- Ricerche lunghe con tanto da leggere e poco da riportare: un subagente economico, solo se l'utente lo ha chiesto.

## Provare

- Mentre si lavora: il solo test toccato, `lune run tests/<nome>` dalla cartella del gioco.
- Prima del commit, una volta: `scripts/lean check`, in background. Stampa solo il riassunto e il percorso del log.
- Dopo il merge: `scripts/lean beta`.

## Frasi nuove nell'interfaccia

Aggiungerle a `lingue/testi.luau`, poi `python3 lingue/traduci.py`: traduce Gemini, non Claude. `tests/lingue` segnala quelle dimenticate.

## Sessione

- Un argomento per sessione; per uno nuovo, `/clear` o una sessione nuova. Prima aggiornare RIPRESA.md in poche righe.
- Compiti semplici: `/effort low` o Sonnet, li sceglie l'utente.
- Plugin spenti in questo progetto: `.claude/settings.json`, `enabledPlugins`. Se ne serve uno, si toglie la sua riga.
