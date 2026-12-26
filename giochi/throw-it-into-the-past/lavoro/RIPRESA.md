# Da dove ripartire (aggiornato 26/12/2026, 10:50 UTC)

Autorizzazioni dell'utente (25/12/2026): ripartire da solo quando si azzera il limite di 5 ore di Claude, far ripartire Codex a ogni suo azzeramento e gestirlo senza chiedere, sempre fino al 95% settimanale e mai oltre. Pubblicare e fare il merge a ogni modifica finita e provata. Al risveglio l'utente vuole un riassunto: cosa è online e a che punto è Codex.

Online: vedi `git log` (ultima revisione nel messaggio di `publish.sh`).

## Fatto

Tutto il progetto approvato: E1 Vichinghi, E2 Samurai, E3 Atlantide (rev. 14), E4 Il Futuro (Neon City, Robot Age, Mars Colony, End of Time, col secondo Portale; rev. 15), G3 Compagni, G5 Crepa nel tempo, G6 Stili, G7 Albero del Tempo, W2 Epoche a piedi, W3 Treno, W4 Notte al museo, W5 Giganti, controller e console. Rev. 16: arredo della piazza di Codex (`art/plaza.mjs`). Rev. 17: architettura del museo di Codex (`art/hall.mjs`). Rev. 18: Portale del Passato di Codex (`art/gate.mjs`), luci abbassate ovunque (`Glow.luau`, sezione Luci di DESIGN.md), schermata di caricamento (`src/first`). Rev. 20: animazioni rifatte allo standard del video dell'utente (sezione Regia di DESIGN.md: qualità di quel video per ogni cosa animata, senza copiarne la scena). Rev. 21: ciclo nuovo, prima metà (Clessidra e Forza, scie che contano, lancio al buio con FROZEN SECOND, tappe, ritorno, freno).

## Da fare

0. **Notte del 26/12/2026.** L'utente: "lavora per tutta la notte autonomamente a tutte queste cose che abbiamo deciso insieme, non fermarti mai". **Rev. 22 online (26/12).** Tutto il resto è finito e unito nella copia di lavoro (`lavoro/scorta.patch.gz`, da applicare dalla radice con `gunzip -c giochi/throw-it-into-the-past/lavoro/scorta.patch.gz | git apply --directory=giochi/throw-it-into-the-past`, poi `node art/build.mjs` e `scripts/check.sh`; si toglie quando è pubblicato): esce insieme come rev. 23 appena passano tutte le prove. Compresa la nuova richiesta: classifica globale su tabelloni in piazza, in tempo reale, e non più nel menu.
   - Rev. 22 (fatta): Sacca del Tempo con la Maestria (al posto del catalogo a destra), schiuse e recinto, HUD semplice "a prova di bambino", colori accesi in tutto il gioco.
   - Lancio multiplo: 2° e 3° posto con i soldi del gioco, 4° (149 Robux) e 5° (249), insieme 349.
   - Negozio: VIP 299 (soldi x1,5, +3 posti nel recinto, clessidra +25%, premio in soldi al giorno, corona, nome d'oro, scia e sacca reali, pedana d'oro; mai fortuna), Soldi x2 per sempre 149, Pacchetto iniziale 79 (una volta sola: soldi, scia esclusiva, un posto nel recinto). **Solo il codice, con gli id vuoti**: i prodotti veri si creano quando il gioco va al pubblico e dopo un sì esplicito.
   - 3 Potenziamenti del Libro: un potere permanente per ogni epoca completata.
   - 6 Museo che si evolve con le rinascite: tenda, marmo, oro, cristallo, cosmico.
   - 5 Spedizioni: creature mandate in un'epoca per 1, 4 o 8 ore, forziere al ritorno anche da fuori.
   - 7 Guardiano del Tempo: ogni 2 ore, alla stessa ora in tutti i server, avviso in alto al centro 5 minuti prima; tutto il server lo respinge, premio per tutti.
   - 9 La Tredicesima Ora (al posto della pioggia di meteore, che c'è nel gioco di riferimento): la torre batte 13 colpi, cielo d'ambra, una lancetta gigante passa sui recinti e le creature toccate cambiano finitura.
   - 4 Paradosso: seconda rinascita, per ultima.
   - **Non approvate**: 2 creature che crescono, 8 gara di lancio, 11 fortuna x2 per il server.
   - Le sei schiuse in MP4 aspettano ancora il giudizio dell'utente: si cambiano solo quelle che non piacciono.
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
