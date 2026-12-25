# Da dove ripartire (aggiornato 25/12/2026, 12:50 UTC)

Autorizzazioni dell'utente (25/12/2026): ripartire da solo quando si azzera il limite di 5 ore di Claude, far ripartire Codex a ogni suo azzeramento e gestirlo senza chiedere, sempre fino al 95% settimanale e mai oltre. Pubblicare e fare il merge a ogni modifica finita e provata. Al risveglio l'utente vuole un riassunto: cosa è online e a che punto è Codex.

Online: vedi `git log` (ultima revisione nel messaggio di `publish.sh`).

## Fatto

Tutto il progetto approvato: E1 Vichinghi, E2 Samurai, E3 Atlantide (rev. 14), E4 Il Futuro (Neon City, Robot Age, Mars Colony, End of Time, col secondo Portale; rev. 15 appena il giro è verde), G3 Compagni, G5 Crepa nel tempo, G6 Stili, G7 Albero del Tempo, W2 Epoche a piedi, W3 Treno, W4 Notte al museo, W5 Giganti, controller e console.

## Da fare

1. **Rev. 15**: se `git log` non ha il commit del Futuro, il giro (`strumenti`, `$S/t/done.txt`) va finito, poi `faults` e avvio, poi `publish.sh`, poi il motore vero (`tests/engine/run.sh meshes|visit|interface|throws|walk`).
2. **Arredo della piazza** rifatto da Codex: prova `codex/scene_plaza.txt`, risultato `$S/cx2/art/plaza.mjs` e `sheets/plaza.png`. Guardalo, poi in `art/build.mjs` aggiungi il file `plaza` e togli da `scenery` le nove voci con lo stesso nome (i nomi doppi non sono ammessi), carica, rigenera, foto, giro, pubblica.
3. **Codex, dopo**: restano miei, in ordine di vista: `props`, `life` e `people`, `icons`, `signs`, `works`, `wonders`. Sempre fino al 95% settimanale (si azzera il 28/12 alle 02:54 UTC). Dopo un riavvio della macchina: `bash $S/codex/start.sh`.
4. **Alla fine**, prima di rendere pubblico il gioco: questionario sui contenuti (risposte in DESIGN.md).

## Foto vere

Il simulatore disegna scatole al posto delle mesh. `strumenti/foto/`: `dump.luau` va in testa a una prova e stampa i pezzi (massimo 64 KB: filtra con `_G.near`, `_G.far`, `_G.least`), `photo.cjs` li fotografa con i modelli veri di `art/out`.

## Se la macchina è nuova

`$S` è la cartella temporanea della sessione: gli script qui dentro ne presuppongono il percorso, da adattare in `strumenti/env.sh`. Riparti con `scripts/setup.sh`, poi chiedi all'utente di rifare l'accesso a Codex dal telefono (`codex login --device-auth`). Codex lavora solo in una copia, senza rete.
