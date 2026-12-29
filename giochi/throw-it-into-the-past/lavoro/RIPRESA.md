# Da dove ripartire (aggiornato 29/12/2026)

Storia, decisioni e incarichi fino al 27/12: `lavoro/STORIA.md` (da cercare, non da leggere tutto). Regole del gioco: `scripts/lean doc`.

- **Online**: beta privata. Ogni push su `main` la pubblica con la CI (`publish-beta.yml`); si controlla con `scripts/lean beta`. La CI salta le simulazioni: si fanno prima con `scripts/lean check`.
- **Permessi già dati**: pubblicare, unire su GitHub, caricare gli asset di questo gioco finiti e controllati. Serve ogni volta un sì: prodotti Robux, DataStore reali.
- **Bocciati**: lancio insieme agli amici, rubare creature, VIP in prova gratis, creatura a numero limitato, pet al seguito, ingranaggi nell'interfaccia.

## Da fare

1. Dal telefono, a mano: animazioni, luci, tempo di caricamento, tocco. Il simulatore non li misura.
2. Dopo ogni pubblicazione: `tests/engine/run.sh meshes|visit|interface|throws|walk|scenes`.
3. Decidere: dopo l'azzeramento di un giocatore dall'Owner, il suo vecchio punteggio resta in classifica (`Board` non scrive gli zeri).
4. Alla fine, prima di renderlo pubblico: questionario sui contenuti (risposte in DESIGN.md) e prodotti veri.
