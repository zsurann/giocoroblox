# Da dove ripartire (aggiornato 26/12/2026, 22:45 UTC)

Autorizzazioni dell'utente (25/12/2026): ripartire da solo quando si azzera il limite di 5 ore di Claude, far ripartire Codex a ogni suo azzeramento e gestirlo senza chiedere, sempre fino al 95% settimanale e mai oltre. Pubblicare e fare il merge a ogni modifica finita e provata. Al risveglio l'utente vuole un riassunto: cosa è online e a che punto è Codex.

Online: vedi `git log` (ultima revisione nel messaggio di `publish.sh`).

## Fatto

Tutto il progetto approvato: E1 Vichinghi, E2 Samurai, E3 Atlantide (rev. 14), E4 Il Futuro (Neon City, Robot Age, Mars Colony, End of Time, col secondo Portale; rev. 15), G3 Compagni, G5 Crepa nel tempo, G6 Stili, G7 Albero del Tempo, W2 Epoche a piedi, W3 Treno, W4 Reperti sempre svegli (la notte è stata tolta il 26/12, su richiesta: sempre giorno e una sola musica), W5 Giganti, controller e console. Rev. 16: arredo della piazza di Codex (`art/plaza.mjs`). Rev. 17: architettura del museo di Codex (`art/hall.mjs`). Rev. 18: Portale del Passato di Codex (`art/gate.mjs`), luci abbassate ovunque (`Glow.luau`, sezione Luci di DESIGN.md), schermata di caricamento (`src/first`). Rev. 20: animazioni rifatte allo standard del video dell'utente (sezione Regia di DESIGN.md: qualità di quel video per ogni cosa animata, senza copiarne la scena). Rev. 21: ciclo nuovo, prima metà (Clessidra e Forza, scie che contano, lancio al buio con FROZEN SECOND, tappe, ritorno, freno).

## Da fare

0. **Notte del 26/12/2026.** L'utente: "lavora per tutta la notte autonomamente a tutte queste cose che abbiamo deciso insieme, non fermarti mai". **Tutto fatto e online**: rev. 22 (sacca, schiuse, recinto, HUD) e rev. 23 (tutto il resto dell'elenco, più la classifica globale su tabelloni in piazza, in tempo reale, al posto del tasto nel menu).
   - Rev. 22 (fatta): Sacca del Tempo con la Maestria (al posto del catalogo a destra), schiuse e recinto, HUD semplice "a prova di bambino", colori accesi in tutto il gioco.
   - Lancio multiplo: 2° e 3° posto con i soldi del gioco, 4° (149 Robux) e 5° (249), insieme 349.
   - Negozio: VIP 299 (soldi x1,5, +3 posti nel recinto, clessidra +25%, premio in soldi al giorno, corona, nome d'oro, scia e sacca reali, pedana d'oro; mai fortuna), Soldi x2 per sempre 149, Pacchetto iniziale 79 (una volta sola: soldi, scia esclusiva, un posto nel recinto). **Solo il codice, con gli id vuoti**: i prodotti veri si creano quando il gioco va al pubblico e dopo un sì esplicito.
   - 3 Potenziamenti del Libro: un potere permanente per ogni epoca completata.
   - 6 Museo che si evolve con le rinascite: tenda, marmo, oro, cristallo, cosmico.
   - 5 Spedizioni: creature mandate in un'epoca per 1, 4 o 8 ore, forziere al ritorno anche da fuori.
   - 7 Guardiano del Tempo: ogni 2 ore, alla stessa ora in tutti i server, avviso in alto al centro 5 minuti prima; tutto il server lo respinge, premio per tutti.
   - 9 La Tredicesima Ora (al posto della pioggia di meteore, che c'è nel gioco di riferimento): la torre batte 13 colpi, cielo d'ambra, una lancetta gigante passa sui recinti e le creature toccate cambiano finitura.
   - 4 Paradosso: seconda rinascita, per ultima.
   - **Non approvate**: 2 creature che crescono, 8 gara di lancio.
   - Le sei schiuse in MP4 piacciono tutte all'utente (26/12): le animazioni non si toccano; uovo, palco e cristalli nuovi di Codex messi col suo sì.
   - **Rev. 24 (26/12, chiesta e approvata dall'utente)**: centro dello schermo libero (riga dell'evento e avvisi piccoli in alto, striscia dell'epoca sopra THROW con elenco di lato, faccia del visitatore accanto alla sacca); click di fortuna a probabilità (NORMAL, LUCKY, SUPER, JACKPOT; 10 NORMAL di fila e il prossimo è LUCKY); due bancarelle accanto al recinto (clessidre e scie) che si aprono passandoci; colori più accesi (`Vivid.luau`); gioco tradotto in 45 lingue (sezione Lingue di DESIGN.md).
   - Da proporre: testo della descrizione della pagina, immagini per la Home, spiegare come far entrare un amico.
   - **Piano "restare e comprare", approvato il 26/12 ("fai tutto quello che hai detto tranne la 9")**, **tutto fatto nella rev. 25** (dettagli in DESIGN.md; prodotti con `asset = 0`, il negozio scrive SOON):
     A) Libro delle versioni (ogni reperto nelle 6 finiture: 1.440 caselle, premi per pagina) + sfide e classifica della settimana (ripartono il lunedì).
     B) Potenziamenti da 15 minuti (soldi x2 39 Robux, fortuna x2 59), pacchi di soldi (30 minuti, 2 ore, 8 ore del proprio guadagno: 49, 129, 399), regalo a un amico, offerta al momento giusto (una alla volta, si chiude con un tocco).
     C) Stagione mensile di 10 livelli gratis con creatura esclusiva + Premium 399; fortuna x2 per tutto il server 199, con il nome di chi la regala.
     **Bocciata**: VIP in prova gratis. Niente finti conti alla rovescia, finestre a raffica o probabilità nascoste; fortuna a pagamento con probabilità in vista e tolta dove la legge lo chiede. Prodotti veri solo quando il gioco è pubblico e con un sì a parte.
   - **Dieci miglioramenti da professionista + tutorial + suoni, approvati il 26/12** ("fai tutto quello che mi hai detto tranne il lancio insieme agli amici"), rev. 26: misure e numeri a distanza (`Analytics`, `Tuning`), inizio semplice (`Config.unlocks`), prima schiusa Crystal, caricamento corto, inviti (`Invites`), vetrina (`Star`), tabellone del sabato (`Config.updates`, vuoto e invisibile: niente aggiornamenti del sabato finché il gioco non esce, scelta dell'utente), distintivi (creati il 26/12, gratis), azzeramento chiesto dall'utente (`Config.saves`, dati vecchi da cancellare solo dopo la pubblicazione della 26), salvataggio ogni 10 secondi (`Config.autosave`) e avvisi (id a zero finché non c'è), tutorial (`Tutorial`). Suoni fatti in casa (`lavoro/suoni`) già online dalla rev. 25: all'utente piacciono; musica del giorno sempre, quella della notte solo nella Notte al museo.
     Mancano: immagini dei distintivi (mostrarle e aspettare il sì), descrizione della pagina (serve un permesso in più sulla chiave, o la incolla l'utente), contenuto dei sabati (proporre: prossimo 2 gennaio 2027).
     **Bocciati**: lancio insieme agli amici, rubare creature.
   - **Rev. 26 online e provata nel motore vero; dati di prima cancellati e verificati (26/12, 22:35 UTC).** I nuovi stanno in `PlayerData_2`.
   - **Rev. 27 in corso**: cose dell'Owner (codice di Codex, unito e rivisto; piedistallo e avatar provati nel motore vero) e 37 icone nuove (`art/marks2.mjs`, famiglia `icons2`, già caricate) al posto delle emoji. Mancano: unione delle icone nel codice, traduzioni delle frasi nuove, tutte le prove, pubblicazione.
1. Da provare con le mani sul telefono: animazioni nuove (rev. 20), luci nuove e tempo della schermata di caricamento (rev. 18).
2. Dopo ogni pubblicazione: `tests/engine/run.sh meshes|visit|interface|throws|walk|scenes`.
3. **Codex, dopo**: restano miei, in ordine di vista: `props` (insegna, scenografia del lancio), `life` e `people`, `icons`, `signs`, `works`, `wonders`. Sempre fino al 95% settimanale (si azzera il 28/12 alle 02:54 UTC). Dopo un riavvio della macchina: `bash $S/codex/start.sh`.
4. **Alla fine**, prima di rendere pubblico il gioco: questionario sui contenuti (risposte in DESIGN.md).

## Foto vere

Il simulatore disegna scatole al posto delle mesh. `strumenti/foto/`: `dump.luau` va in testa a una prova e stampa i pezzi (massimo 64 KB: filtra con `_G.near`, `_G.far`, `_G.least`), `photo.cjs` li fotografa con i modelli veri di `art/out`.

## Icona e immagini della pagina

`vetrina/`: icona 2 (trasformazione) e 4 immagini della pagina, scelte dall'utente, **caricate e approvate da Roblox** il 26/12 (icona `88509367877184`; pagina `96436819818225`, `102569517969755`, `85679982769267`, `106631681609033`). Caricare altre immagini richiede un nuovo sì. `vetrina/studio/` le rifà: copiarla in `$S/ic`, scompattare `guard.txt.gz` in `$S/viv/guard.txt`, poi `S=$S NODE_PATH=$(npm root -g) node go.cjs lancio:1920 icona1:1536` (escono in `$S/ic/out`, l'icona va ridotta a 512).

## Video delle animazioni

`strumenti/film/run.sh nome '{segno,taglia,"oggetto",epoca}'`: fa recitare la schiusa vera, la fotografa a 30 fotogrammi al secondo con i modelli di `art/out` e ci mette sopra le scritte vere. Niente audio, luci e particelle di Roblox.

## Se la macchina è nuova

`$S` è la cartella temporanea della sessione: gli script qui dentro ne presuppongono il percorso, da adattare in `strumenti/env.sh`. Riparti con `scripts/setup.sh`, poi chiedi all'utente di rifare l'accesso a Codex dal telefono (`codex login --device-auth`). Codex lavora solo in una copia, senza rete.

## Cose dell'Owner (chieste il 26/12, le fa Codex)
Targhetta [OWNER] sulla testa e in chat, avviso d'ingresso solo in quel server, statua col suo avatar in piazza, aura e aureola uniche, pannello con tutti i poteri (soldi, reperti, eventi, volo, espulsioni...). Owner = `game.CreatorId`, lo decide il server; mai in classifica. Compiti: `codex/m_owner.txt` (modelli, copia cx2) e `codex/code_owner.txt` (codice, copia cxc). Va nella revisione dopo la 26.
