# Da dove ripartire (aggiornato 29/12/2026)

Storia, decisioni e incarichi fino al 27/12: `lavoro/STORIA.md` (da cercare, non da leggere tutto). Regole del gioco: `scripts/lean doc`.

- **Online**: beta privata. Ogni push su `main` la pubblica con la CI (`publish-beta.yml`); si controlla con `scripts/lean beta`. La CI salta le simulazioni: si fanno prima con `scripts/lean check`.
- **Permessi già dati**: pubblicare, unire su GitHub, caricare gli asset di questo gioco finiti e controllati. Serve ogni volta un sì: prodotti Robux, DataStore reali.
- **Bocciati**: lancio insieme agli amici, rubare creature, VIP in prova gratis, creatura a numero limitato, pet al seguito, ingranaggi nell'interfaccia.

## Lavoro a metà (29/12, 07:15 UTC, fermato per il limite d'uso)

Sul ramo `claude/funny-ramanujan-jc3zpa`, PR in bozza. **Non unire: non è finito e l'insieme non è mai stato provato.** Otto agenti fermati a metà; il loro codice va riletto prima di fidarsi. Specifiche vincolanti: `lavoro/{RETE,UI,PREMI,VIVO,COLORE,OWNER}.md`.

| Parte | Stato | Agente |
| --- | --- | --- |
| Epoche in una linea, migrazione, premi sul server | scritti, prove in correzione | ac11833fc157ebb8e |
| Rete 3D (`Web.luau`) | finita, provata da sola | ac93d28665ae1cfeb |
| Lazo, volo, presente (`Present.luau`) | iniziati | ac93d28665ae1cfeb |
| Cattura (`Births`, `Reveals`) | modificata, prove non finite | adadb27d2c801bc7b |
| UI nuova, Time Book, GIFTS, CLAIM ALL | in scrittura | a449597c622111ef4 |
| Negozio, gratis per l'Owner, regalo pass, VIP senza fortuna | in scrittura | a5f1ea98781f4356f |
| Mappa viva (`Ambient`, suoni in `lavoro/suoni/ambiente`, da caricare) | iniziata | a7c6d054b1024387d |
| Owner Panel come nel video | solo specifica | a739c5982ccc97993 |
| Controllo qualità, fase A | iniziato | a7bf225f688ce4326 |

Incarichi completi, aggiunte e ultimi passi di ogni agente: `lavoro/incarichi/ripresa/<nome>.md`. Si riprende con SendMessage al codice in tabella; se la macchina è stata azzerata, agente nuovo con quel file.

**Mandato (29/12)**: "riprendi automaticamente alle 12:01 ora italiana, senza il mio consenso [...] ti autorizzo ora a fare tutto [...] scegli tu. io sarò inattivo". Vale per finire, caricare, creare i prodotti del listino, unire e pubblicare questo lavoro, a prove passate. Le scelte fatte da soli si scrivono qui sotto, così l'utente le trova.

Decisioni dell'utente: x2 FORCE 99, WELCOME PACK 9; tutti i prodotti vanno creati (`python3 scripts/prodotti.py --crea`, subito prima di pubblicare); +1/+2 THROW come prodotti nascosti, non pass; niente fortuna nel VIP. Da nascondere a mano nel Creator Hub: prodotti di fortuna e tutti i "Gift:".

Poi, in ordine: finire le parti (al massimo 3-4 agenti insieme, 4 processori), passaggio colori sulla mappa fissa, unione, tutte le prove (`boosts`: tasto PassShop alto 41,7 px invece di 44; `back`: scaduto a 20 minuti, da rifare), controllare che la prova `future` tolta sia coperta, 45 lingue (`lingue/traduci.py`), `scripts/check.sh`, prodotti, merge, `scripts/lean beta`, `tests/engine/run.sh`.

## Da fare

- **Più raro = più grande, sempre con effetto wow** (utente, 29/12). Oggi cresce solo con la taglia (`Config.sizes`, 1-1.8): la materia (`Config.marks`, Amber-Eclipse) non ingrandisce. Una funzione sola in `Rules` che unisca taglia e materia, usata da museo, recinto, rivelazione e negozio; controllare spazio tra i piedistalli e centro dello schermo libero. Si fa col montaggio dei pet nuovi.
- **Pet nuovi in Blender** (utente, 29/12): prima solo il draghetto (`/home/user/wt-pet`, `art/pets/`). Se piace all'utente: skill o preset per rifare gli altri 14 in fretta.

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
