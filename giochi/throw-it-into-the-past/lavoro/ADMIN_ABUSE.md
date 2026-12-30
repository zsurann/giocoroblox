# Admin abuse e pannello Owner (30/12/2026)

L'utente vuole un pannello Owner con solo cose utili e funzionanti, e un evento "admin abuse" come nei giochi grandi, coerente col nostro. Riferimento: Throw An Egg Into Space (Luck Hour: x5, poi x10 negli ultimi 15 minuti; Admin Abuse: un'ora, x10 e regali per tutto il tempo; esserci all'inizio e restare).

## Lo spettacolo: TIME CHAOS
Una sola riga di stato (`inizio`, `durata`, chi) in MemoryStore piu' MessagingService: le fasi si calcolano dall'ora del server con una funzione pura (`Rules.chaos(inizio, durata, adesso)`), cosi' ogni server, anche aperto a meta', e' alla stessa fase senza altri messaggi.
- Durate: 10, 30, 60 minuti. Prima, un conto alla rovescia scelto: subito, 5, 15, 60 minuti. STOP in un tocco, con conferma.
- Fasi (parti della durata): 1. IL PORTALE IMPAZZISCE 0-25% fortuna x3 e pioggia di regali; 2. TEMPESTA DEL TEMPO 25-50% fortuna x5, tempesta, finiture piu' rare; 3. GIGANTI 50-75% fortuna x5, prede piu' grandi, Guardiano; 4. GRAN FINALE 75-100% fortuna x10, soldi x2, piogge continue, crepa; alla fine fuochi e premio.
- Pioggia di regali: pacchi 3D che cadono attorno ai giocatori, uguali per tutti, si prendono toccandoli; premi piccoli decisi dal server (cash in secondi di guadagno, a volte un lancio d'oro), con un massimo a testa per ondata. Mai a pagamento.
- Premio di presenza: chi c'e' stato almeno il 60% dell'evento e c'e' alla fine riceve lanci d'oro e la scia esclusiva TIME CHAOS (una volta sola). Il tempo si conta nel salvataggio, quindi cambiare server non lo azzera.
- Chi gioca vede: banner in alto con nome della fase, moltiplicatore e tempo; il centro resta libero. Calma e grafica leggera rispettate.

## Il pannello
Prima pagina nuova CHAOS (la piu' usata): il tasto grande, durata, conto alla rovescia, STOP, e i tasti a mano per la regia (pioggia di regali, tempesta, crepa, Guardiano, effetti, messaggio), con cosa e' acceso e per quanto.
Correzioni: eventi che arrivano anche ai server aperti dopo; UNBAN anche per ban vecchi (per nome o id); WALK che non tocca la velocita' personale; RESTART chiamato per quello che e'; conferma su REMOVE admin; registro filtrato; coda e letture con un limite.
