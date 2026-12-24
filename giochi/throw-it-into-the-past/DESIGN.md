# Throw It Into The Past

**Fantasia:** lancio una cianfrusaglia in uno squarcio nel tempo e lei riemerge subito nel mio museo, invecchiata di migliaia di anni e trasformata.

**Ciclo di 30 secondi:** scegli un oggetto → tocchi THROW e resta in scena solo la mira → fermi il cursore sull'epoca che vuoi → l'oggetto vola nello squarcio, gli anni scorrono all'indietro → la terra trema e il reperto sorge nel museo → produce soldi → compri più gittata o un oggetto nuovo.

**La novità:** la barra non chiede "più forte che puoi" ma "quando?". Ogni coppia oggetto + epoca è una ricetta con il suo posto nel museo: 6 oggetti × 8 epoche = 48 scoperte. I posti vuoti sono sempre in vista.

**Obiettivo di sessione:** raggiungere l'epoca successiva (il tasto +REACH dice quanti livelli mancano), chiudere una serie d'epoca, finire le 3 missioni di oggi.

**Perché tornare domani:** il museo guadagna anche da spenti (8 ore, metà resa), la prossima rinascita aspetta, e ogni giorno ci sono 3 lanci d'oro in regalo, 3 missioni nuove e un'epoca fortunata diversa.

**Perché invitare amici:** ci si scambiano i reperti; +10% soldi per ogni amico nel server; i musei sono affiancati e i lanci passano tutti dallo stesso squarcio, quindi si vedono.

**Primi 60 secondi:** nessun menu. Un tocco su THROW apre la mira, il secondo lancia, il primo lancio è sempre una scoperta.

## Regole

- Epoche: Grandpa 10-200 anni, Pirate 200-500, Castle 500-1.500, Pharaoh 1.500-10.000, Ice 10.000-1 milione, Dino 1-230 milioni, Lava Age 230 milioni-4,5 miliardi (nasce la Terra), Big Bang 4,5-13,8 miliardi (inizia il tempo). Sulla barra hanno la stessa larghezza; più gittata hai, più epoche ci stanno e più serve mira. Oltre le 6 epoche il cursore rallenta in proporzione, così il PERFECT dura sempre almeno quanto a 6.
- Ogni lancio è due sorteggi: la **taglia** (Normal x1, Big x2, Huge x5, Colossal x15) e il **segno del tempo**, cioè di cosa è fatto il reperto quando riemerge (Plain x1, Amber x2, Crystal x4, Cosmic x10, Paradox x30). Si combinano: un COLOSSAL PARADOX è 1 su 333.000.
- "1 in N" è la rarità senza fortuna, uguale per tutti. Il record personale sta in classifica ("Rarest") e resta dopo la rinascita. Da 1 su 1.000 lo sa tutto il server.
- Fortuna, sempre scritta mentre si mira. Si moltiplicano: PERFECT di fila (x2, x3... fino a x6; un errore azzera), epoca fortunata del giorno x3, lancio d'oro x10, TIME STORM x4. Più una cosa è rara, più la fortuna la aiuta (peso × fortuna ^ posizione).
- PERFECT: centro dell'epoca (30% della sua larghezza). La serie è la vera abilità del gioco.
- Le probabilità a varie fortune sono nel Time Book, calcolate dalle stesse liste usate per il sorteggio.
- Doppioni: il reperto tiene la taglia migliore e il segno migliore, anche da lanci diversi, e guadagna +10% per copia. Nessun lancio è sprecato.
- Serie d'epoca: 3 reperti diversi della stessa epoca raddoppiano i suoi soldi, 6 li quadruplicano.
- Ogni scoperta: +10% soldi per sempre.
- Numeri in `src/shared/Config.luau`, ritmo verificato da `tests/pacing.luau`.

## Ogni giorno (UTC)

- 3 lanci d'oro al primo ingresso. Si accendono con GOLDEN (tasto G) prima di lanciare; solo guadagnati giocando, mai venduti.
- 3 missioni uguali per tutti, a rotazione su 5; ognuna dà 2 lanci d'oro, da sola. La più vicina alla fine è sempre in vista.
- Niente "serie di giorni" da perdere: chi salta un giorno non viene punito.

## Rinascita

- Serve un numero di scoperte: 18, poi 24, 30, 36, 42, 48. Azzera soldi, gittata, oggetti e museo; dà +100% soldi per sempre (x2, x3, x4...). Restano lanci d'oro, missioni, serie di PERFECT e record.
- Ritmo simulato: la prima arriva in circa 16 minuti, le successive in 22, 35, 45, 62 e 85; museo completo in circa 160 (6 secondi a lancio, senza rinascite). Dal livello 32 la gittata rincara meno (x1,25 invece di x2,1), perché le ultime epoche rendono solo 5 volte la precedente.

## Classifica globale

- Contano prima le rinascite, poi le scoperte del museo di adesso. A pari merito resta davanti chi c'era.
- Tasto TOP (dopo la prima scoperta): dice sempre a che posto sei e apre o chiude il riquadro con i primi 5 e la tua riga. Parte chiuso; la scelta resta salvata. Il riquadro non prende i tocchi.
- `src/server/Board.luau`: OrderedDataStore `Museums`, chiave `User_<userId>`, valore `rinascite * 1000 + scoperte`. Ogni minuto si scrivono i punteggi cambiati e si leggono i primi 100; il proprio posto si aggiorna subito. Se Roblox non risponde resta l'ultima lettura.
- Per le richieste di cancellazione dati va indicata anche questa chiave, oltre a `PlayerData`.

## Codici

- Tasto CODES: si scrive il codice, il server risponde e paga in lanci d'oro. Ogni codice vale una volta per giocatore, anche dopo una rinascita. Non si vendono.
- La lista sta in `src/server/Codes.luau`, mai in ReplicatedStorage: lì chiunque la leggerebbe. Nuovo codice = una riga (`NOME = lanci d'oro`, maiuscolo e senza spazi) e pubblicare; per ritirarlo si toglie la riga.
- Un tentativo al secondo, testo al massimo di 30 caratteri.

## Eventi

Ogni 15 minuti ce n'è uno di 3 minuti, a turno e uguale in tutti i server. Il conto alla rovescia è sempre in vista.

- TIME STORM: fortuna x4.
- ECHO: ogni lancio vale 2 copie.
- SLOW TIME: il cursore va alla metà della velocità, quindi PERFECT è più facile.

## Scambi

- Un reperto passa intero, con taglia, segno e copie. Da 1 a 4 per lato, e servono entrambi i lati: niente regali, che sono il trucco più comune contro i più piccoli.
- Si riceve solo ciò che si potrebbe già lanciare (oggetto comprato, epoca raggiunta): nessuno salta il gioco.
- Ogni modifica annulla i "pronto". Dopo due "pronto" passano 4 secondi in cui chiunque può fermare tutto.
- Su ogni casella c'è quanto rende. Un rifiuto blocca nuove richieste per 60 secondi.
- Registro (DataStore `Trades`): una riga per scambio con esito, ora e reperti dati. Prima si scrive l'intenzione nei due salvataggi, poi la riga decide, poi i reperti si spostano. Se il server cade in un punto qualsiasi, al rientro ognuno legge la riga e i due musei tornano d'accordo: niente doppioni né perdite.
- Storico: dalla finestra TRADE si rivedono gli ultimi 20 scambi, uno per pagina, con chi, quando e cosa. Resta dopo la rinascita.
- Attivi solo per chi può scambiare secondo le regole Roblox (`IsPaidItemTradingAllowed`).

## Aspetto e spettacolo

Riferimento di qualità: *Throw An Egg Into Space*. Mondo, storia e animazioni sono originali.

- Mondo: prato a scacchi, piazza-orologio con le lancette che girano all'indietro, squarcio dentro un astrolabio d'oro, sei isole con un reperto gigante (una per epoca), musei con piedistalli tondi e bordi dorati.
- La mira (`src/client/Aim.luau`) si apre solo con THROW: sparisce tutto il resto, il personaggio va sulla sua pedana con l'oggetto sopra la testa, la camera gli va alle spalle, traiettoria e squarcio prendono il colore dell'epoca puntata. Si lancia toccando ovunque, la X (o Q) torna indietro.
- La barra (`src/client/TimeBar.luau`) è un quadrante d'oro con lampadine che si rincorrono: una vetrina per epoca con il righello degli anni, al centro il bersaglio PERFECT con il reperto da scoprire ("?") o già trovato, lancetta con gemma e scia, ticchettio più acuto per le epoche lontane, lucchetto col colore della prossima epoca. Stesse proporzioni su telefono, tablet e PC. Al tocco: anello, scintille, verdetto a tutto schermo.
- Ogni lancio è una scena (`src/client/Cinematic.luau`): caricamento con luce risucchiata nell'oggetto → scatto delle braccia e onda d'urto → volo con doppia elica, rallentatore davanti allo squarcio e tuffo → galleria del tempo che attraversa davvero ogni epoca → palco con sagoma nera e tre battiti (a ogni battito il colore può salire di rarità, e un segno del tempo ne aggiunge uno a sorpresa) → esplosione di colore con nome e rarità → caduta dal cielo nel museo dentro una colonna di luce, con i vicini che saltano a onda. Telefoni e controller vibrano nei momenti forti. 6,6-7,7 secondi per una scoperta, 2,2-2,5 per un doppione (intera se è 1 su 100 o più raro), così la ripetizione non annoia. I tempi stanno in `Config.show`, uguali per server e client.
- COLOSSAL o 1 su 1.000: raggi arcobaleno, coriandoli a raffica, colonna di luce sul reperto.
- I reperti saltellano e mostrano quanto rendono. I tasti si gonfiano, si schiacciano e suonano; comprare, rinascere e non avere soldi hanno ognuno la sua risposta.
- Suoni: solo audio ufficiale Roblox (`src/client/Sound.luau`).
- Chi attiva "riduci movimento" in Roblox non ha scosse né cambi di campo visivo.

## Dispositivi

PC, tablet e telefono alla pari: interfaccia in proporzione allo schermo, solo orizzontale su mobile, tocco, tastiera (E per mirare e lanciare, Q per tornare indietro, G per il lancio d'oro, 1-6 per gli oggetti) e grilletto del controller per lanciare.

## Cosa prende e cosa no da *Throw An Egg Into Space*

- Presi come principi: ogni lancio è una lotteria con un "1 in N" da raccontare, la fortuna si vede, c'è sempre un traguardo vicino, un motivo quotidiano.
- Lasciato fuori apposta: l'allenamento della forza, la parte di cui i loro giocatori si lamentano. Da noi conta la mira.

## Fuori da questa versione

Acquisti in Robux.

## Gioco di prova su Roblox

Privato, creato il 24/12/2026: universo `10793933079`, place `130249087637231`. Si aggiorna con `PATCH https://apis.roblox.com/assets/v1/assets/<place>` (chiave Open Cloud nell'ambiente) a ogni modifica finita. Nome e 6 giocatori per server impostati; la descrizione è vuota.
