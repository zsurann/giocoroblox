# Da dove ripartire (aggiornato 25/12/2026, sera)

Autorizzazioni dell'utente (25/12/2026): ripartire da solo quando si azzera il limite di 5 ore di Claude, far ripartire Codex a ogni suo azzeramento e gestirlo senza chiedere, sempre fino al 95% settimanale e mai oltre. Pubblicare e fare il merge a ogni modifica finita e provata. Al risveglio l'utente vuole un riassunto: cosa è online e a che punto è Codex.

Online: vedi `git log` (ultima revisione nel messaggio di `publish.sh`).

## Fatto

Tutto il progetto approvato: E1 Vichinghi, E2 Samurai, E3 Atlantide (rev. 14), E4 Il Futuro (Neon City, Robot Age, Mars Colony, End of Time, col secondo Portale; rev. 15), G3 Compagni, G5 Crepa nel tempo, G6 Stili, G7 Albero del Tempo, W2 Epoche a piedi, W3 Treno, W4 Notte al museo, W5 Giganti, controller e console. Rev. 16: arredo della piazza di Codex (`art/plaza.mjs`). Rev. 17: architettura del museo di Codex (`art/hall.mjs`). Rev. 18: Portale del Passato di Codex (`art/gate.mjs`), luci abbassate ovunque (`Glow.luau`, sezione Luci di DESIGN.md), schermata di caricamento (`src/first`). Rev. 20: animazioni rifatte allo standard del video dell'utente (sezione Regia di DESIGN.md: qualità di quel video per ogni cosa animata, senza copiarne la scena). Rev. 21: ciclo nuovo, prima metà (Clessidra e Forza, scie che contano, lancio al buio con FROZEN SECOND, tappe, ritorno, freno).

## Da fare

0. **Ciclo nuovo, seconda metà** (approvata: "si fai il ciclo completo"): i reperti si schiudono in creature (sei schiuse, una per rarità, falso finale per le due più alte), recinto a terra, finestra PEN. L'utente guarda sei video MP4, uno per rarità, e dice quali schiuse gli piacciono (`strumenti/film/`). Poi prove e pubblicazione.
   - **Codice già scritto e non ancora pubblicato** (revisioni 22-26: tutto l'elenco qui sopra, Paradosso compreso): `lavoro/scorta.patch.gz`, da applicare a questa cartella con `gunzip -c lavoro/scorta.patch.gz | git apply --directory=giochi/throw-it-into-the-past` dalla radice, poi `node art/build.mjs` e `scripts/check.sh`. Si toglie quando è pubblicato.
1. Da provare con le mani sul telefono: animazioni nuove (rev. 20), luci nuove e tempo della schermata di caricamento (rev. 18).
2. Dopo ogni pubblicazione: `tests/engine/run.sh meshes|visit|interface|throws|walk`.
3. **Codex, dopo**: restano miei, in ordine di vista: `props` (insegna, scenografia del lancio), `life` e `people`, `icons`, `signs`, `works`, `wonders`. Sempre fino al 95% settimanale (si azzera il 28/12 alle 02:54 UTC). Dopo un riavvio della macchina: `bash $S/codex/start.sh`.
4. **Alla fine**, prima di rendere pubblico il gioco: questionario sui contenuti (risposte in DESIGN.md).

## Foto vere

Il simulatore disegna scatole al posto delle mesh. `strumenti/foto/`: `dump.luau` va in testa a una prova e stampa i pezzi (massimo 64 KB: filtra con `_G.near`, `_G.far`, `_G.least`), `photo.cjs` li fotografa con i modelli veri di `art/out`.

## Video delle animazioni

`strumenti/film/run.sh nome '{segno,taglia,"oggetto",epoca}'`: fa recitare la schiusa vera, la fotografa a 30 fotogrammi al secondo con i modelli di `art/out` e ci mette sopra le scritte vere. Niente audio, luci e particelle di Roblox.

## Se la macchina è nuova

`$S` è la cartella temporanea della sessione: gli script qui dentro ne presuppongono il percorso, da adattare in `strumenti/env.sh`. Riparti con `scripts/setup.sh`, poi chiedi all'utente di rifare l'accesso a Codex dal telefono (`codex login --device-auth`). Codex lavora solo in una copia, senza rete.
