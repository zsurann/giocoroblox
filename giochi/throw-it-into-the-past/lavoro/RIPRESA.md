# Da dove ripartire (aggiornato 25/12/2026, 03:25 UTC)

Autorizzazioni dell'utente (25/12/2026): ripartire da solo quando si azzera il limite di 5 ore di Claude, far ripartire Codex a ogni suo azzeramento e gestirlo senza chiedere, sempre fino al 95% settimanale e mai oltre. Pubblicare e fare il merge a ogni modifica finita e provata.

Online: revisione 11 (oggetti O1-O8, W1, G1, G2, G4, R1-R5, F1-F3, console), provata anche nel motore vero.

## Prossimi passi

1. **Farfalla e palla di vetro di Codex** (id già caricati: 138791027141814, 87201184876812). Le modifiche sono in `modelli/farfalla-mondo.patch` (`git apply` dalla radice; stessa cosa in `git stash`). Il giro completo era in corso su `$S/run`: 11 prove su 17 passate, nessun errore; mancavano scenes, auto, pc, full-pc, full-tablet, full-phone e i guasti. Esito in `$S/t/done.txt`. Se passa: applica, costruisci, commit, push, pubblica, `tests/engine/run.sh meshes`.
2. **Codex**: `codex/auto.sh` è già avviato e riparte da solo alle 06:44 UTC con `queue.txt` (11 oggetti), poi `eras.txt` (6 epoche). Controlla `queue.log` alle 06:48. Guarda ogni foglio in `$S/cx2/sheets` prima di usare un modello, poi `strumenti/swap.sh <id>`.
3. **Fase 2, epoche nuove**: i 16 modelli vichinghi approvati sono in `modelli/era_viking.mjs`, da caricare e mettere nel gioco.
   - Ordine per anni: grandpa 10-200, pirate 200-400, samurai 400-700, castle 700-1000, viking 1000-1500, pharaoh 1500-10000, atlantis 10000-20000, ice 20000-1e6, dino, lava, space. Guadagni da riscalare con `roblox-simulator-economy`.
   - Salvataggi: `reach` per epoca vecchia → nuova: 1→1, 2→2, 3→4, 4→6, 5→8, 6→9, 7→10, 8→11, con un numero di versione nel salvataggio e una prova Lune.
   - Secondo portale verso il futuro: neon, robot, mars, end. Le linguette del Book devono scorrere; i piani del museo si aggiungono da soli (`Config.museum.eras`).
4. **Fase 3**: W2 Epoche visitabili, W3 Treno del Tempo, W4 Notte al museo, W5 Creature, G3 Compagni, G5 Crepa nel tempo, G6 Stili, G7 Albero del Tempo.
5. **Alla fine**, prima di rendere pubblico il gioco: questionario sui contenuti (risposte in DESIGN.md).

## Se la macchina è nuova

`$S` è la cartella temporanea della sessione: gli script qui dentro ne presuppongono il percorso, da adattare in `strumenti/env.sh`. Riparti con `scripts/setup.sh`, poi chiedi all'utente di rifare l'accesso a Codex dal telefono (`codex login --device-auth`). Codex lavora solo in una copia, senza rete.
