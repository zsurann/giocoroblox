# Da dove ripartire (aggiornato 30/12/2026)

- **Beta 53 (30/12)**: UI 3D (`Skin.luau`, `art/ui3d`), ruota della fortuna fuori dai menu (`Wheel.luau`, prodotto `spins_3`), Owner Panel rivisto con TIME CHAOS (`Chaos.luau`), RESET PROGRESS e DATA RESET anche sull'Owner. GitHub Actions fermo per pagamento: prove in locale e pubblicazione con `scripts/publish-beta.sh`.
- **Ritmo**: `tests/pacing` ammette l'errore di misura sulla singola rinascita; con 2424 semi la seconda fa -3,4% e la terza -3,9%.
- **Beta 57 (31/12)**: pacchetto dell'utente provato in Studio. Barra TIME CHAOS in cima (`Ui.topRoom`, `Hud.makeRoom`), ruota primo tasto a sinistra, tinte con `SceneSkins.model.json` (TextureID ignora l'alfa: mai Transparency > 0 con Overlay), texture della prima schiusa pronte all'ingresso, preda del portale a forma di volpe d'ombra. Da guardare: telefono vero e console.
- **Beta 56 (31/12)**: scritte 3D della scoperta (NameWorld, Letters), pulsante LANCIA col retino, suoni nuovi (lavoro/suoni/FONTI.md; la musica resta quella di prima per scelta dell'utente), difetti di Studio corretti. TIME CHAOS segue l'interruttore THIS SERVER / ALL SERVERS. Suoni ancora vecchi: swing, chirp1-4, rustle1-2, flap, gust.
- **Beta 54 (30/12)**: scoperta del pet rifatta (`Capsule.luau`, `World.luau`, cifre 3D in `OddsWorld.luau`; regia in `art/scoperta/REGIA.md`, skill `scoperta-pet`) e aspetto dell'Owner nuovo (`OwnerLook.luau`, `art/owner`, modello 122525740677483): aureola, ali, quadrante, scie e scritta legati allo stesso rintocco ogni 12 secondi. Da guardare in Studio: colori, luci, fluidità.

Storia, decisioni e incarichi fino al 27/12: `lavoro/STORIA.md` (da cercare, non da leggere tutto). Regole del gioco: `scripts/lean doc`.

- **Online**: beta privata. Ogni push su `main` la pubblica con la CI (`publish-beta.yml`); si controlla con `scripts/lean beta`. La CI salta le simulazioni: si fanno prima con `scripts/lean check`.
- **Permessi già dati**: pubblicare, unire su GitHub, caricare gli asset di questo gioco finiti e controllati. Serve ogni volta un sì: prodotti Robux, DataStore reali.
- **Bocciati**: lancio insieme agli amici, rubare creature, VIP in prova gratis, creatura a numero limitato, pet al seguito, ingranaggi nell'interfaccia.

## Stato (30/12)

- **Tutto unito sul ramo** `claude/funny-ramanujan-jc3zpa`: interfaccia di `lavoro/UI2.md`, suoni, lancio animato, 15 pet di Blender (caricati, numeri in `art/pets-assets.json`), grandezza che cresce con la rarità (`Rules.grandeur`). Niente lavoro solo locale: a fine consegna sempre push.
- **Beta del 30/12, 00:42**: l'ha pubblicata Codex da `codex/beta-29`, con l'interfaccia e i pet vecchi. L'utente l'ha bocciata: la sostituisce questo ramo.
- **Mai tornare a versioni prima del 29/12**: il codice vecchio legge male le epoche dei salvataggi nuovi. Dopo ogni pubblicazione, UPDATE OLD SERVERS dal pannello Owner.
- **Azzeramento totale autorizzato dall'utente (30/12)** prima della beta: `Config.saves = "_3"`. Ripartono da zero progressi, tabelloni, pannello Owner (admin, note, incassi) e potenziamenti accesi, proprietario compreso. I dati di prima restano su Roblox, non letti.
- **Uniti il 30/12**: gameplay solo Forza (poteri d'epoca con 8 tesori, rinascite 34 + 9), scoperta del pet, mondo nello stile dei pet (10 texture caricate, numeri in `art/texture/assets.json`) e viaggio nel tempo cinematografico. Dopo la beta: ricaricare i 46 modelli con la sfumatura nei vertici (`node art/build.mjs`), provandone prima uno in Studio.
- **Gameplay solo Forza** (utente, 30/12): via il livello della rete, 16 tesori in ogni epoca, clessidre e scie solo alle bancarelle con le frecce; copia `/home/user/wt-forza`, entra nella stessa beta.
- **Prove su GitHub**: primo giro 35 minuti contro 52+ (28 con il simulatore in cache). Il limite ora è `pad` (26 minuti): dividere in due `pad`, `guardian` e `full-*` dopo l'unione del gameplay.
- **Una sola beta** (utente, 30/12): si pubblica solo quando sono uniti anche mondo (`/home/user/wt-mondo`), scoperta del pet (`/home/user/wt-scoperta`) e viaggio nel tempo (`/home/user/wt-viaggio`), con tutte le prove verdi sull'insieme.
- **Prodotti**: tutti e 20 creati il 30/12 (chiesti dall'utente), numeri in `Config`. Resta da nascondere a mano nel Creator Hub l'elenco che stampa `python3 scripts/prodotti.py`.
- **Beta del 30/12**: revisione 49, tutti da zero (`Config.saves = "_3"`); la seconda pubblicazione accende il negozio.
- **Modo di lavorare**: skill `delega`, sempre.

**Mandato (29/12)**: "riprendi automaticamente alle 12:01 ora italiana, senza il mio consenso [...] ti autorizzo ora a fare tutto [...] scegli tu. io sarò inattivo". Vale per finire, caricare, creare i prodotti del listino, unire e pubblicare questo lavoro, a prove passate. Le scelte fatte da soli si scrivono qui sotto, così l'utente le trova.

Decisioni dell'utente: x2 FORCE 99, WELCOME PACK 9; tutti i prodotti vanno creati (`python3 scripts/prodotti.py --crea`, subito prima di pubblicare); +1/+2 THROW come prodotti nascosti, non pass; niente fortuna nel VIP. Da nascondere a mano nel Creator Hub: prodotti di fortuna e tutti i "Gift:".

## Da fare

- **Mondo nello stile dei pet** (utente, 29/12): texture e colori coerenti, saturi e vividi. In lavorazione in `/home/user/wt-mondo` (tavolozza `src/shared/Palette.luau`, `art/texture`).

1. Dal telefono, a mano: animazioni, luci, tempo di caricamento, tocco. Il simulatore non li misura.
2. Dopo ogni pubblicazione: `tests/engine/run.sh meshes|visit|interface|throws|walk|scenes`.
3. Decidere: dopo l'azzeramento di un giocatore dall'Owner, il suo vecchio punteggio resta in classifica (`Board` non scrive gli zeri).
4. Alla fine, prima di renderlo pubblico: questionario sui contenuti (risposte in DESIGN.md) e prodotti veri.

## Consegne e scelte della ripresa (29/12, dalle 12:01)

- **Negozio**: finito e provato sul server. Listino: 5 pass, 3 lanci permanenti nascosti, 7 prodotti, 5 regali. Chi paga una cosa che ha già ne riceve il valore in soldi. +2 THROWS non si vende a chi ha già uno dei due.
- **Ordine obbligato per i prodotti**: pubblicare il codice con `asset = 0`, chiudere i server vecchi, poi `prodotti.py --crea` e pubblicare i numeri. I server vecchi cancellano dai salvataggi i pass che non conoscono.
- **Da nascondere a mano**: x2 LUCK, x2 LUCK FOR ALL, SEASON PREMIUM, i 5 "Gift:", i 3 lanci.
- **Lingue**: aggiungere x2 FORCE, WELCOME PACK, THANK YOU e gli avvisi nuovi del negozio; togliere "LUCKY and up weigh x{1}, 2 clicks at least".
- **Regole, epoche, premi**: finiti; prove Lune verdi tranne `lingue` (mancano le traduzioni), 12 simulazioni server passate. Prima traversata a 212 minuti, tutto il gioco a 710 (limite 720).
- **Pubblicando**: riavviare subito i server vecchi (`Update.luau`, 1 minuto) e non tornare più alla versione prima: il codice vecchio legge male le epoche dei salvataggi nuovi.
- **Scelta**: chi aveva già creature del futuro guadagna molto di più (Neon da 4.000 a 30 milioni). Lasciato così: non toglie niente a nessuno e la beta è privata.
- **Da correggere nelle prove client**: `shop.test:66` (`next == ""`, `#more == 0`), `season.test:58` (`Rules.claimSeason(save)`), `lingue/testi.luau:106,115` (FUTURE PORTAL).
- **Mappa viva e colori**: finiti e riletti; 19 suoni caricati, numeri in `Sound.luau` (in revisione da Roblox alle 17:05). Da guardare nel gioco vero: colori di portale, prato e orizzonte; costo nel MicroProfiler, voce "Ambient" (tetto 0,5 ms).
- **Agenti**: dal pomeriggio del 29/12 solo Sonnet, per volontà dell'utente; il capo controlla e corregge.
- **Controllo qualità server**: fatto (migliaia di salvataggi vecchi provati, nessuna perdita). Corretti: orologio indietro a inizio settimana o mese, limite su `Net.Train`, destinatario del regalo salvato prima di pagare. 13/13 prove server.
- **Owner Panel**: finito, confrontato col video. Per foto leggibili nel simulatore: `RBX_HEADLESS_FONTS` (vedi scratchpad `ui/run2.sh`).
