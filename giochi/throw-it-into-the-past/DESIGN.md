# Throw It Into The Past

**Fantasia:** lancio un oggetto prezioso in un portale nel tempo e lui torna indietro, invecchiato di migliaia di anni, e si schiude in una creatura del tempo che vive nel mio museo.

**Ciclo di 30 secondi:** capovolgi la Clessidra gigante e prendi Forza → THROW: resta in scena solo la mira, fermi il cursore più in alto che puoi, senza sapere dove arriverà → l'oggetto attraversa le epoche, tocca il punto più lontano, il tempo si riavvolge e torna a casa con le sfere d'oro → il reperto si schiude in una creatura → va nel recinto, davanti a tutti, e produce soldi → compri alla bancarella una clessidra più grande o una scia più forte → più Forza, più lontano, epoche con creature che rendono di più.

**La novità:** ci si allena con il tempo stesso (la sabbia della Clessidra) e si lancia nel passato: ogni coppia oggetto + epoca è una ricetta: l'epoca decide l'animale, l'oggetto decide cosa porta addosso. 16 oggetti × 15 epoche (11 nel passato, 4 nel futuro) = 240 creature. I posti vuoti sono sempre in vista.

**Obiettivo di sessione:** la tappa successiva (il riquadro in alto dice dove arriva un PERFECT e quanta Forza manca), la prossima clessidra, chiudere una serie d'epoca, finire le 3 missioni di oggi.

**Perché tornare domani:** il museo guadagna anche da spenti (8 ore, metà resa), la capsula del tempo ha maturato il reperto sepolto ieri, la prossima rinascita aspetta, e ogni giorno ci sono 3 lanci d'oro in regalo, 3 missioni nuove e un'epoca fortunata diversa.

**Perché invitare amici:** ci si scambiano i reperti; +10% soldi per ogni amico nel server; i musei sono affiancati e i lanci passano tutti dallo stesso squarcio, quindi si vedono.

**Primi 60 secondi:** nessun menu. Un tocco su THROW apre la mira, il secondo lancia, il primo lancio è sempre una scoperta.

## I primi minuti

- Appena si apre il gioco una storia di sette secondi, in basso (`src/client/Tutorial.luau`): il tesoro vola nel Portale, torna antico, si schiude, la creatura fa soldi. Si salta quando si vuole. Si rivede da MENU → impostazioni → HOW TO PLAY.
- Poi una mano mostra dove toccare, un passo alla volta (`Rules.lesson`): lancia, allenati, rilancia, compra la prima clessidra seguendo le frecce per terra. Alla fine 3 lanci d'oro. In mira la mano preme proprio quando la gemma è in cima: il tempo si impara guardandola.
- All'inizio ci sono solo THROW e TRAIN: gli altri tasti arrivano uno alla volta con le scoperte (`Config.unlocks`), e chi arriva si fa notare.
- La prima schiusa di tutte è almeno Crystal (`Config.firstMark`).

## Inviti e novità

- Da TRADE si invita un amico. Alla prima visita riceve 3 lanci d'oro. Alla terza scoperta ne arrivano 5 a chi l'ha invitato, anche se è fuori dal gioco. Una volta per amico, fino a 20 amici.
- All'ingresso del museo gira su un piedistallo la creatura più rara già atterrata. In piazza, davanti all'orologio, il tabellone conta i secondi fino al prossimo aggiornamento di `Config.updates`. Se non ce n'è uno in programma mostra l'ultimo uscito. Finché il gioco non è pubblico l'elenco è vuoto e il tabellone non c'è (scelta dell'utente, 26/12).
- Il server misura i primi passi, il caricamento, le epoche, le rinascite e gli acquisti. Raggruppa gli incassi fino alla prossima spesa o all'uscita. ConfigService regola i numeri con `tuning` e prova tutti i tasti da subito con `all_buttons`.
- Distintivi spenti finché gli id sono a zero. Alla partenza di una spedizione Roblox può proporre le notifiche una volta per partita, solo con `Config.notify.voyage` compilato.

## Regole

- Epoche: Grandpa 10-200 anni, Pirate 200-400, Samurai 400-700, Castle 700-1.000, Viking 1.000-1.500, Pharaoh 1.500-10.000, Lost Atlantis 10.000-20.000, Ice 20.000-1 milione, Dino 1-230 milioni, Lava Age 230 milioni-4,5 miliardi (nasce la Terra), Big Bang 4,5-13,8 miliardi (inizia il tempo). Oltre l'ottava il viaggio non si allunga: si corre di più.
- Un'epoca nuova si può inserire ovunque in `Config.eras`: il salvataggio ricorda l'elenco che conosceva (`timeline`) e `Rules.repair` alza la Forza di chi arrivava più in là, così nessuno perde un'epoca già raggiunta. Va rifatto il conto dei guadagni con `tests/pacing.luau`.
- Ogni lancio è due sorteggi: la **taglia** (Normal x1, Big x2, Huge x5, Colossal x15) e il **segno del tempo**, cioè di cosa è fatto il reperto quando riemerge (Plain x1, Amber x2, Crystal x4, Cosmic x10, Paradox x30, Eclipse x100). Si combinano: un COLOSSAL PARADOX è 1 su 333.000, un ECLIPSE da solo 1 su 33.000.
- "1 in N" è la rarità senza fortuna, uguale per tutti. Il record personale sta in classifica ("Rarest") e resta dopo la rinascita. Da 1 su 1.000 lo sa tutto il server.
- Fortuna, sempre scritta mentre si mira. Si moltiplicano: PERFECT di fila (x2, x3... fino a x6; un errore azzera), epoca fortunata del giorno x3, lancio d'oro x10, TIME STORM x4. Più una cosa è rara, più la fortuna la aiuta (peso × fortuna ^ posizione).
- **Livelli di fortuna**: il server sorteggia per ogni lancio NORMAL 80% (1 o 2 sfere, +50% l'una, fino a x2), LUCKY 15% (3, +75%, x3,25), SUPER 4% (4, +100%, x5), JACKPOT 1% (5, +200%, x11). I pesi sopra NORMAL si moltiplicano per 1 + log2(fortuna del lancio): con x16 diventano 44 / 42 / 11 / 3%. Lancio d'oro, o 10 NORMAL di fila (il conto si legge nella mira): almeno LUCKY. I pass non cambiano mai questi pesi. Le probabilità stanno in BOOK > ODDS (`Config.orb`, `Rules.rollLevel`).
- Le sfere: un anello si stringe, si tocca quando è nel verde (dito, E o R2). Fuori tempo vale metà. Il server rifà il sorteggio con gli stessi numeri e più fortuna: il reperto può solo migliorare. L'ultima (le ultime due da SUPER in su) è d'oro ed esce al ritorno. Un doppione NORMAL resta svelto e senza sfere; da LUCKY in su il viaggio è sempre intero.
- Davanti al Portale il livello si scopre dal colore: verde LUCKY, viola SUPER. Il JACKPOT ha la sua scena di 3 secondi: notte, cinque stelle che si accendono sul cerchio, buio, esplosione d'oro.
- PERFECT: dall'87% della colonna in su. FROZEN SECOND: l'ultima striscia (dal 96,5%), potenza x1,2 e fortuna x2: può sfondare in una tappa o in un'epoca che la Forza da sola non raggiunge ancora. La serie di PERFECT è la vera abilità del gioco.
- Le probabilità a varie fortune sono nel Time Book, calcolate dalle stesse liste usate per il sorteggio.
- Doppioni: il reperto tiene la taglia migliore e il segno migliore, anche da lanci diversi, e guadagna +10% per copia. Nessun lancio è sprecato.
- Serie d'epoca: ogni 4 reperti diversi della stessa epoca i suoi soldi raddoppiano (x2, x4, x8, x16).
- Ogni scoperta: +10% soldi per sempre.
- Numeri in `src/shared/Config.luau`, ritmo verificato da `tests/pacing.luau`.

## Clessidra, Forza e lancio al buio

- **Clessidra** (TRAIN, tasto R, freccia giù): la si scaglia in alto, fa mezzo giro e si riprende, un giro ogni 2 secondi da sola; STOP o THROW la fermano. Ogni giro dà Forza = sabbia della clessidra × scia × rinascite × Albero del Tempo. I conti li fa il server (`train` in `init.server.luau`), un giro alla volta; chi sta vicino vede tutto (attributo `Flip`).
- **Granello d'oro**: ogni tanto (9-17 secondi) compare in un punto a caso per 4 secondi. Toccarlo accende SAND RUSH: 6 secondi con giri doppi in velocità e in sabbia. Chi non lo prende non perde nulla.
- **12 clessidre** e **11 scie** si comprano con i soldi alle due **bancarelle** accanto al proprio recinto (`Stalls.luau`): ci si passa vicino e il negozio si apre da solo, con la clessidra che gira o i nastri che ondeggiano, quanto moltiplica e quanto costa. Le clessidre si comprano in ordine, le scie anche saltando. Conta sempre la scia migliore, qualunque si indossi. Un "!" rosso sopra la bancarella dice che i soldi bastano.
- **Lancio al buio**: la colonna dice solo la potenza; tappa ed epoca si scoprono in volo. Ogni epoca ha 3 tappe (I, II, III), ognuna con +4% di fortuna in più.
- **Andata e ritorno**: nel punto più lontano il tempo si ferma, i pezzi dell'anello tornano al loro posto e il reperto, ancora in ombra, ripercorre le epoche al contrario fino a casa. Doppioni: niente ritorno, si resta brevi.
- **Freno** (si tocca la striscia sopra THROW): si apre di lato l'elenco delle epoche raggiunte e si sceglie quella da non superare, per tornare a prendere le scoperte che mancano. Il server lo controlla.
- Chi giocava prima non perde nulla: la vecchia gittata è diventata la Forza che serve per arrivare dove già arrivava.

## La Rete, i tesori e la Maestria

- **Si potenzia solo il giocatore**: la Forza decide l'epoca, l'epoca decide quanto si trova. La rete non ha livelli e non dà bonus: cambia veste da sola con l'epoca più lontana raggiunta (tela, cuoio, oro, cristallo, cosmica: `Config.nets`, `art/bags.mjs`), e quella reale è dei VIP. I soldi comprano clessidre, scie, posti nel recinto e posti del lancio.
- **16 tesori, in ogni epoca, dal primo lancio**, ognuno 1,6 volte più raro del precedente (Lotus 37%, Baby Dragon 1 su 3.000 senza fortuna). La fortuna del lancio moltiplica tutti tranne il Lotus di 1 + log2 (come i livelli di fortuna). Sorteggio e percentuali vengono dalla stessa lista (`Rules.treasureOutcomes`); "1 in N" comprende il tesoro. La primissima schiusa è sempre il Lotus.
- **L'epoca dopo è sempre meglio**: i tesori rendono da 1 a 40, le epoche almeno 6 volte la precedente; lo stesso reperto vale almeno 6 volte di più nell'epoca dopo (`tests/rules.luau`). Durante l'allenamento la barra dice quanto (`NEXT x6`).
- **Frecce d'oro**: quando i soldi bastano per la prossima clessidra o scia, portano alla sua bancarella, con un avviso la prima volta. Clessidre e scie si comprano solo lì.
- **Maestria**: ogni tesoro ha 5 stelle (5, 15, 30, 80, 200 lanci); ognuna dà +20% ai soldi delle sue creature, per sempre, anche dopo la rinascita.
- **MY TREASURES** (L1): 16 caselle con percentuale, stelle e quanto manca alla prossima; quelli mai trovati in ombra.

## Lancio multiplo

- Ogni lancio può portare più oggetti insieme, ognuno con il suo sorteggio: si comincia da uno. Il 2° e il 3° posto si comprano con i soldi del gioco (500K e 10T, `Config.hands`) e restano dopo la rinascita; il 4° e il 5° sono pass (149 e 249 Robux, insieme 349).
- Gli oggetti volano a ventaglio attorno al primo e li vedono tutti. Le sfere migliorano il primo. Alla fine il più raro ha la schiusa completa (a pari rarità vince una scoperta), gli altri escono in fila con il conto breve.

## Negozio Robux

- I pass si prendono una volta sola e per sempre (`Config.passes`). **`asset` è 0 finché il gioco non è pubblico: il negozio scrive SOON e non si può comprare niente.** I prodotti veri si creano dopo il sì dell'utente.
- **VIP 299**: soldi x1,5 (anche da fuori), +3 posti nel recinto, clessidra più svelta (+25% sabbia a giro), 30 minuti di guadagno in regalo ogni giorno, corona, nome d'oro, scia e sacca reali, pedana d'oro. Mai fortuna.
- **x2 CASH 149**: soldi doppi per sempre. **x2 FORCE 99**: Forza doppia a ogni giro di clessidra, per sempre. **STARTER PACK 79**: 20 minuti di guadagno (almeno 5.000), scia SPARK, un posto nel recinto. **WELCOME PACK 9**: 10 minuti di guadagno (almeno 2.000) e scia THANK YOU, una volta sola.
- **Lanci in più** (`hand4` 149, `hand5` 249, `hands` 349): valgono per sempre come i pass, ma si vendono come prodotti (`unlisted`), anche per sé: Roblox vende i pass anche sulla pagina del gioco, senza le nostre probabilità né il controllo del paese.
- **L'Owner ha tutto gratis**: il negozio manda le stesse richieste, il server consegna senza finestre (`Shop.give`). Dal suo pannello regala pass e prodotti a chi vuole, anche per nome utente a chi è fuori.
- Chi paga una cosa che ha già (può succedere solo comprando fuori dal gioco) ne riceve il valore in soldi (`Config.boost.worth`).
- **Creazione**: `python3 scripts/prodotti.py` mostra il catalogo, `--crea` crea ciò che manca e scrive i numeri in Config. I numeri si pubblicano solo quando nessun server vecchio è più acceso: chi non conosce un pass nuovo lo toglie dal salvataggio. Poi, nel Creator Hub, si nascondono i prodotti elencati in fondo.
- Quattro schede: FOREVER (pass), BOOSTS, CASH, SEASON. **Potenziamenti** da 15 minuti di gioco: soldi x2 (39) e fortuna x2 (59); a gioco spento si fermano, comprarne altri allunga. La fortuna si vende solo dove è permesso, con ODDS prima dell'acquisto. **Pacchi di soldi** (49, 129, 399): 30 minuti, 2 ore, 8 ore del proprio guadagno, senza contare i potenziamenti accesi.
- **Fortuna x2 per tutto il server** (199): 15 minuti, si somma a quella già accesa, dice a tutti chi l'ha offerta (`ServerLuck` e `ServerLuckBy` su workspace). Si vende solo dove è permesso, con ODDS.
- **Regali**: il tasto FOR ME passa agli altri giocatori del server e tutto ciò che si tocca va a loro, pass compresi (prodotti `gift_<pass>`). Il server controlla che non l'abbiano già e che il prezzo regionale di chi paga non sia più basso (`GetUsersPriceLevelsAsync`). Il regalo arriva anche a chi è uscito.
- **Consegna** (`src/server/Shop.luau`): la ricevuta si conferma solo quando è nel salvataggio di chi ha pagato; il numero della ricevuta impedisce doppie consegne, anche del regalo.
- **Offerta al momento giusto** (`src/client/Offers.luau`): il posto in più quando il recinto è pieno, il pacco più piccolo che basta quando mancano soldi. Una alla volta, almeno 10 minuti tra due, 3 al massimo per partita, mai la stessa due volte; via con un tocco o da sola dopo 15 secondi. Finché i prodotti non esistono non compare.
- I lanci in più a pagamento sono oggetti casuali comprati: si vendono solo dove la legge lo permette (`CanBuyThrows`), con il tasto ODDS prima dell'acquisto.

## Ogni giorno (UTC)

- 3 lanci d'oro al primo ingresso. Si accendono con GOLDEN (tasto G) prima di lanciare; solo guadagnati giocando, mai venduti.
- 3 missioni uguali per tutti, a rotazione su 5; ognuna dà 2 lanci d'oro, da sola. La più vicina alla fine è sempre in vista.
- Niente "serie di giorni" da perdere: chi salta un giorno non viene punito.

## Ogni settimana (da lunedì, UTC)

- 3 sfide uguali per tutti, a rotazione su 8 (`Config.week`): 8 lanci d'oro ciascuna, da sole. Contano solo ciò che si fa in quella settimana.
- Gara dei PERFECT: classifica della settimana sull'altra faccia dei tabelloni in piazza e in QUESTS → Weekly. Premi in lanci d'oro: 50 al primo, 30 fino al 3°, 20 fino al 10°, 8 fino al 100°. Chi torna dopo li trova ad aspettarlo; traguardo WEEK HERO.
- Il premio si paga 180 secondi dopo il cambio di settimana, a classifica ferma, una volta sola (`contest` nel salvataggio). OrderedDataStore `Week_<numero>`: anche questa chiave va indicata per la cancellazione dei dati.

## Stagione del mese (UTC)

- Un tema per ogni mese dell'anno (`Config.season.months`). 10 tappe da 50 a 5.500 punti; i punti si fanno giocando come sempre (lancio 1, PERFECT 2, visitatore 10, spedizione 25, Guardiano 40). Chi gioca un'oretta al giorno arriva in fondo in circa tre settimane.
- Fila per tutti: lanci d'oro, soldi (in minuti del proprio guadagno), un potenziamento e, alla decima, **la creatura del mese** come bonus per il recinto. Si trova solo in quel mese e torna dopo un anno.
- **Season Premium 399**, ogni mese: altri 10 premi, comprese le tappe già passate: la scia del mese subito, la versione reale della creatura alla fine. Contiene lanci d'oro, quindi vale come fortuna a pagamento: tasto ODDS accanto al prezzo e niente vendita dove è vietata. Mostra sempre quanto manca davvero alla fine.
- I premi arrivano da soli, e chi non è entrato a fine mese trova quelli raggiunti la volta dopo (`Rules.startSeason`). Creature e scie restano per sempre in `souvenirs`.
- I bonus delle schegge e della stagione richiedono la specie corrispondente nel recinto. Ogni lancio allena ogni specie presente una volta, due con PERFECT. Vale il bonus più alto per categoria (soldi, fortuna, regali). Nessuna creatura segue il giocatore.

## Rinascita

- Serve un numero di scoperte: 34, poi 9 in più ogni volta, fino al museo intero. Azzera soldi, Forza, clessidra e museo; dà +100% soldi (x2, x3, x4...) e +50% sabbia per sempre. Le scie acquistate con soldi del gioco e i loro bonus si azzerano. Restano scie dei pass e delle stagioni, stelle di Maestria, lanci d'oro, missioni, serie di PERFECT, record e la capsula sepolta.
- **Albero del Tempo (G7)**: ogni rinascita dà un seme da piantare in uno dei cinque rami, 5 livelli ciascuno, per sempre. LUCKY SAP +10% fortuna; DEEP ROOTS +2 ore e +10% di guadagno da spenti; GOLDEN FRUIT +1 lancio d'oro al giorno; QUICK SPROUT più sabbia a ogni giro; COOL SHADE +20% dai visitatori. Si apre da REBIRTH > TIME TREE e la chioma cresce a ogni seme (`src/client/Tree.luau`).
- Ritmo simulato (giocatore bravo: le 11 epoche del passato in circa 3 ore, prima rinascita a circa mezz'ora) in `tests/pacing.luau`, che stampa i tempi e fallisce se si allontanano dagli obiettivi.

## Paradosso

- La seconda rinascita (`Config.paradox`), dal tasto ♾️ nella finestra REBIRTH. Serve arrivare a 10 rinascite, poi 15, 20 e così via.
- Si perdono anche le rinascite e l'Albero del Tempo. Le scie acquistate con soldi del gioco e i loro bonus si azzerano. Restano scie dei pass e delle stagioni, stelle di Maestria, poteri del Libro, posti nel recinto, lanci multipli, traguardi e acquisti. Ciò che si apre con le rinascite (Portale del Futuro, moli delle Spedizioni) resta aperto.
- Ogni Paradosso dà +900% soldi (x10, x19, x28...) e +200% sabbia per sempre, e un cielo nuovo che si alza dietro al museo e che vedono tutti: ENDLESS SUNSET, AURORA NIGHT, CANDY GALAXY, GOLDEN ETERNITY. Dal quarto in poi resta l'ultimo.
- Scena (`Moments`, 8 secondi): si apre una porta, ne esce l'altro sé, ci si viene incontro con le mani tese, il tempo si rompe come uno specchio e dietro a chi l'ha rotto sorge il cielo.
- In classifica un Paradosso vale più di qualunque numero di rinascite: `paradossi * 1000000 + rinascite * 1000 + scoperte`.

## Creature e recinto

- Ogni reperto nuovo si schiude in una creatura: la specie è quella dell'epoca (`Config.pals`), addosso porta l'oggetto lanciato ("Crown Mouse"). Taglia e segno del reperto diventano i suoi.
- **Recinto** (piano terra, `src/client/Pen.luau`): un prato chiuso dai cordoni del museo. Lì le creature camminano, volano o saltano, ognuna col passo della sua specie; salutano il padrone e ogni 4 secondi fanno un salto con i soldi che ne escono. Tutti le vedono, nessuno le tocca. Il server scrive solo chi c'è (attributo `Keys` di `Plot.Pen`); il resto lo fa ogni client, senza fisica né traffico. Di altri musei se ne disegnano al massimo 24, 12 col tocco, 6 con la grafica leggera.
- **Rendono solo quelle nel recinto**: ognuna i suoi soldi, più un aiuto a tutte le altre secondo il segno (+2% Plain ... +35% Eclipse, `Config.pen.boost`).
- **Posti**: 4 gratis, fino a 24, ognuno costa 5 volte il precedente, solo soldi del gioco. Chi giocava prima parte con un posto per ogni scoperta che aveva: i suoi guadagni non scendono.
- **PEN** (`src/client/PenPanel.luau`): EQUIP BEST in un tocco (il bollino dice quando conviene), si mette o si toglie una creatura, +1 SLOT, SELL EXTRAS vende le copie in più di chi sta fuori (ne resta sempre una). Chi è nel recinto non si vende per sbaglio.
- Se c'è posto una creatura nuova entra da sola; se no il gioco dice che il recinto è pieno. La più bella non si perde mai: resta nel Libro del Tempo e nella collezione.

## Spedizioni

- Dal molo davanti al museo una creatura parte in mongolfiera per un'epoca già scoperta e torna da sola, anche a gioco chiuso (`Config.voyages`): 1 ora (10 minuti di guadagno, 1 creatura), 4 ore (30 minuti, 3 creature, 1 lancio d'oro), 8 ore (1 ora, 5 creature, 2 lanci d'oro).
- Una mongolfiera subito, la seconda con 1 rinascita, la terza con 3. Chi viaggia non sta nel recinto; più è grande e rara, più fortuna porta (scritta prima di partire). Una rinascita nel frattempo non la perde.
- Il server estrae tutto quando si apre il forziere, una volta sola. Scene in `src/client/Voyage.luau`: decollo col passeggero, atterraggio, forziere che lancia fuori le creature, la più rara per ultima.

## Potenziamenti del Libro

- Trovare 8 tesori diversi di un'epoca (`Config.powerFinds`) accende il suo potere per sempre, anche dopo la rinascita (`Config.powers`): soldi, sabbia, fortuna, posti nel recinto, ore di riposo, regali dei visitatori, un lancio d'oro al giorno. Si legge in fondo alla pagina dell'epoca, prima ancora di averlo.
- La scena: i reperti dell'epoca escono da terra uno a uno, girano come le ore di un orologio e si fondono nel potere (`Moments.power`).

## Libro delle versioni

- Ogni reperto si colleziona in tutti e 6 i marchi: 16 oggetti x 15 epoche x 6 = **1.440 caselle**, dal tasto VERSIONS del Libro. La casella presa una volta resta per sempre, anche dopo rinascite, paradossi e scambi.
- Una "pagina" è una riga: tutti i 16 oggetti di un'epoca in un marchio. Completa dà lanci d'oro (2, 4, 6, 10, 20, 40) e soldi per sempre (+1, 2, 3, 5, 8, 12%): `Config.pages`.
- Nel salvataggio `versions` è una maschera di bit per reperto; `pageCash` è la somma già fatta, perché il guadagno si calcola spesso. I salvataggi vecchi partono dal marchio che hanno.
- Traguardi: TIME COLLECTOR (100, 500, 1.440 versioni) e PAGE KEEPER (1, 10, 60 pagine).

## Museo che si evolve

- Con le rinascite cambia materia (`Config.museumLooks`): fiera itinerante, marmo (1), oro (3), cristallo (5), cosmico (8). Lo vedono tutti; solo bellezza, i bonus restano quelli della rinascita.
- Dopo la rinascita il museo nuovo sorge da terra pezzo per pezzo, dal cancello alla terrazza (`src/client/Facade.luau`). La finestra della rinascita dice quale sarà il prossimo.

## Museo a piani

- A terra c'è il recinto. Sotto terra la collezione dei reperti: 5 epoche per piano, 16 oggetti su due file, ognuna in una sala scavata nella roccia, con l'ascensore di vetro (tasto FLOORS o F alla cabina).
- La pianta sta in `src/shared/Hall.luau`. Il server scrive solo che cosa c'è in ogni museo (attributi in `Finds`); i reperti li costruisce ogni telefono, solo per il piano che sta guardando e una sala sotterranea alla volta (`src/client/Museum.luau`, `Strata.luau`). Così il museo può crescere senza pesare.

## Officina, capsula, visitatori

- **Officina** (FORGE): copie dello stesso reperto si fondono per salire di segno: 5 per Amber, 9 per Crystal, 14 per Cosmic. Ne resta sempre una. Più su servono la capsula o la fortuna.
- **Capsula del tempo**: si seppellisce un reperto; dopo 20 ore riemerge con un segno in più, fino a Paradox. Nel frattempo non rende. Una alla volta; nessuna fretta e niente da perdere.
- **Visitatori**: ogni due minuti e mezzo un personaggio di un'epoca fa il giro del recinto con un desiderio nel fumetto (un oggetto, un'epoca, una taglia, un segno o un PERFECT). Se un lancio lo esaudisce paga 60 secondi di guadagno e un lancio d'oro; se no saluta e lascia comunque 20 secondi.
- Decide tutto il server (`Rules.fuse`, `bury`, `digUp`, `wish`, `granted`); niente di questo si compra.

## Il creatore

- Solo il proprietario personale del gioco, riconosciuto dal server. All’ingresso: fanfara, avviso in alto e riga in chat, solo qui. Targa [OWNER], aureola e schegge orbitanti al posto della corona VIP. In piazza, davanti alla bancarella, il suo avatar saluta dal piedistallo.
- MENU → OWNER: regali e moderazione (PLAYERS), eventi e annunci filtrati (WORLD), volo e aspetto (ME), presenze e avviso di riavvio (SERVER). In volo si guarda in alto o in basso per cambiare quota. L’evento scelto prende il posto di quello in corso per la sua durata, poi torna l’orario normale.
- I soldi partono da un secondo di guadagno senza potenziamenti, almeno 2.000. La Forza vale 100 giri. Le epoche aperte così restano fino alla rinascita, come le scie di prova. Il reset conserva acquisti, ricevute e storico degli scambi.
- Il creatore resta fuori dalle classifiche globale e settimanale e non riceve premi di classifica.

## Classifica globale

- Contano prima i Paradossi, poi le rinascite, poi le scoperte del museo di adesso. A pari merito resta davanti chi c'era.
- Sta nella mappa, non sullo schermo: tre tabelloni grandi a due facce in piazza, tra un sentiero e l'altro, più quello piccolo accanto alla pedana di ogni museo. I primi 8 con foto, Paradossi, rinascite e scoperte; sotto, la propria riga se si è più giù.
- In tempo reale: chi cambia posto ci scorre e, se sale, brilla d'oro. Con i movimenti ridotti le righe cambiano e basta.
- `src/server/Board.luau`: OrderedDataStore `Museums` (tutti i nomi finiscono con `Config.saves`: cambiandolo si riparte da zero, i dati vecchi restano come copia), chiave `User_<userId>`, valore `paradossi * 1000000 + rinascite * 1000 + scoperte`. Chi sale si vede entro un secondo nel suo server e, se entra tra le righe mostrate, un messaggio (MessagingService) lo dice subito agli altri server. Ogni 15 secondi si scrivono i punteggi cambiati e si rileggono i primi 100. Se Roblox non risponde resta l'ultima lettura.
- Per le richieste di cancellazione dati va indicata anche questa chiave, oltre a `PlayerData`.

## Traguardi e profilo

- QUESTS apre DAILY con le tre missioni di oggi. ACHIEVEMENTS raccoglie 44 traguardi permanenti senza scadenza. Contano lanci, PERFECT, serie migliore anche oltre il limite della fortuna, sfere prese, ricette diverse, epoche complete, rarità, singoli segni, copie fuse, capsule aperte, visitatori accontentati, scambi conclusi, rinascite e soldi guadagnati anche da spenti.
- Il bollino segnala i premi pronti. CLAIM ritira un premio alla volta, una volta sola. Ogni traguardo dà un lancio d’oro, l’ultimo di ogni serie anche un titolo. Il confronto in `tests/pacing.luau` ammette al massimo il 3% di anticipo medio per rinascita.
- SETTINGS salva i due volumi a passi del 10%, la grafica leggera e le richieste di scambio. La grafica leggera riduce le particelle e nasconde ombre, arredi lontani, scie e visitatori degli altri musei. Chi disattiva le richieste può ancora proporre scambi.
- TITLES permette di scegliere fra i titoli ottenuti con la rarità o i traguardi. AUTOMATIC segue il record di rarità. Il server controlla il titolo scelto e lo mostra a tutti.
- RECORDS mostra i dati personali, il nome del reperto più raro quando noto, la resa massima e il posto mondiale se disponibile. Ogni ricetta conta una volta anche dopo scambi e rinascite. Dai vecchi salvataggi si recuperano le informazioni rimaste nel museo, nella capsula, nelle missioni e nello storico.

## Codici

- Nella scheda SETTINGS: si scrive il codice, il server risponde e paga in lanci d'oro. Ogni codice vale una volta per giocatore, anche dopo una rinascita. Non si vendono.
- La lista sta in `src/server/Codes.luau`, mai in ReplicatedStorage: lì chiunque la leggerebbe. Nuovo codice = una riga (`NOME = lanci d'oro`, maiuscolo e senza spazi) e pubblicare; per ritirarlo si toglie la riga.
- Un tentativo al secondo, testo al massimo di 30 caratteri.

## Eventi

Ogni 12 minuti parte un evento di 3 minuti, sincronizzato fra i server. In 9 eventi ci sono 3 Slow Time (★), 2 Echo e 2 Time Storm (★★), una Crepa e una Tredicesima Ora (★★★). Il Guardiano (★★★★) segue un orario separato. Il conto alla rovescia è sempre in vista.

- TIME STORM: fortuna x4.
- ECHO: ogni lancio vale 2 copie.
- SLOW TIME: il cursore va alla metà della velocità, quindi PERFECT è più facile.
- TIME GUARDIAN: ogni due ore, alle ore pari UTC e cinque minuti, su tutti i server insieme (`Config.guardian`). Cinque minuti prima l'annuncio in alto al centro con il conto alla rovescia. Afferra l'anello del Portale ed esce col volto; ogni lancio lo ricaccia di 1, un PERFECT di 2, e ne servono 10 per giocatore in 3 minuti. Se cade, 5 minuti di guadagno e 3 lanci d'oro a tutti quelli sul server; se no ride e se ne va, senza perdite. In quel periodo niente notte. Scena in `src/client/Guardian.luau`, modelli in `art/guardian.mjs`.
- LA TREDICESIMA ORA: evento a turno con gli altri (`Config.thirteen`). La piazza batte tredici rintocchi contati in cielo, poi una lancetta d'oro lunga quanto il parco fa tre giri in quasi tre minuti e passa sopra i recinti di tutti. A ogni passaggio il server tocca, per ciascun giocatore, una creatura a caso tra quelle del recinto che possono migliorare e ne alza il segno: Ambra 70, Cristallo 25, Cosmico 5, pesi divisi tra i soli segni più rari del suo. Se nessuna può migliorare arriva un lancio d'oro. Gratis, senza lanciare: basta essere sul server. Scena in `src/client/Thirteen.luau`, modello in `art/thirteen.mjs`.
- TIME CRACK (G5): il cielo si spacca davanti al Portale e ogni lancio di chiunque lo ricuce di 1, un PERFECT di 2. Servono 12 punti in solitaria e 24 al massimo in gruppo. Il progresso non arretra dopo un rientro. Se si chiude in tempo, chi ha lanciato almeno una volta riceve 2 minuti di guadagno e 2 lanci d'oro; se no si spegne da sola, senza perdite. Il conto sta sul server (`workspace.Crack`, da 0 a 1), la scena in `src/client/Crack.luau`.

## Stili (G6)

22 stili solo estetici in SETTINGS > STYLES: 8 portali, 8 scie, 6 feste. Il primo di ogni tipo è di tutti, gli altri si aprono da soli appena raggiunto un traguardo già in gioco (`need` in `Config.styles`): niente Robux e niente caso. Il portale cambia colore solo per chi lo sceglie; la scia la vedono tutti (attributo `Trail` del giocatore); la festa scoppia sulle proprie rivelazioni, sugli atterraggi e sugli acquisti. Il server controlla ogni scelta (`Rules.wear`).

## Reperti sempre svegli (W4)

Nel gioco è sempre giorno e i reperti sono sempre svegli (scelta dell'utente, 26/12/2026). Nelle sale sotto terra i reperti vicini saltano giù dai piedistalli e fanno il giro del posto a saltelli, tutti allo stesso passo, quindi non si scontrano; quelli lontani stanno al loro posto. Raggio: 80 stud su PC e console, 46 col tocco, 32 con la grafica leggera. Solo bellezza: guadagni e premi non cambiano. Sta in `src/client/Effects.luau`.

## Epoche a piedi (W2)

- Dal prompt ai piedi del Portale, o da FLOORS > TIME TRAVEL, si sceglie un'epoca: aperta se nel museo c'è almeno un suo reperto. Il personaggio sale a spirale nel Portale, vola di persona sul fiume del tempo attraverso tutte le epoche fino a quella scelta e cade dal cielo sull'isola.
- Ogni isola (`Lands`, uguale per server e client): la scena gigante dell'epoca, otto statue dei suoi reperti (con il proprio segno; in ombra e con "???" quelli da scoprire), cinque abitanti che parlano e danno indizi, piante e angoli dell'epoca, cielo e aria nei suoi colori.
- Cinque **schegge del tempo** per epoca: in cima alla scalata di pietre, sull'isolotto in fondo alla fila, sulla terrazza sotto il bordo, dietro una statua, sopra la molla. Ognuna vale 60 secondi di guadagno, la quinta 3 lanci d'oro. Restano per sempre, anche dopo la rinascita. Traguardi a 5, 25 e 45.
- Il server accetta una scheggia solo se esiste, l'epoca è aperta e il personaggio è entro 30 stud. L'isola la costruisce ogni client per sé: gli altri giocatori nella stessa epoca si vedono.
- Chi cade torna all'arrivo. HOME, B o il cancello riportano sulla propria pedana. Con meno movimento (accessibilità) la camera non trema, come nel resto del gioco.

## Il Futuro (E4)

- Sopra il Portale del Tempo ne galleggia un altro, più piccolo, ciano e magenta: gira al contrario. Finché non lo si apre dorme, grigio e lento.
- Dalla prima rinascita compare il tasto PAST / FUTURE (T, levetta sinistra premuta, o tocco): decide da che Portale si lancia. La Forza è una sola: il Portale del Futuro dorme finché non se ne ha abbastanza (2 milioni, dopo la prima rinascita), poi si sveglia da solo.
- Quattro epoche: Città al neon (tra 50 anni), Era dei robot (200), Colonia su Marte (2.000), Fine del Tempo (da 1 milione a 1.000 miliardi). Le loro scene galleggiano in cielo attorno alla piazza.
- Il viaggio corre sullo stesso binario dopo un vuoto, e ogni epoca vale doppio in durata. L'epoca fortunata del giorno resta tra quelle del passato.
- La rinascita richiude il Portale: riaprirlo è più veloce ogni volta. Il server decide: un lancio dal Portale chiuso o un acquisto prima della rinascita non fanno nulla.
- Ritmo (simulato, giocatore bravo): Portale aperto a 34 minuti, Marte a 2 ore, museo intero (240 reperti) in meno di 4 ore.

## Compagni del tempo (G3)

- Chi trova le cinque schegge di un'epoca riceve per sempre la sua creatura. Quindici: Tick-Tock (topolino, soldi), Captain Beak (pappagallo, regali dei visitatori), Sakura (volpina, fortuna), Pebble (draghetto, soldi), Rune (corvo, fortuna), Goldie (scarabeo, soldi), Bubbles (cavalluccio marino, soldi), Snowball (mammut, regali), Chomp (dinosauro, fortuna), Ember (salamandra, soldi), Nebula (balenottera di stelle, fortuna), Pixel (gattino olografico, soldi), Bolt (cagnolino robot, regali), Zip (marziano, fortuna), Eternity (cigno di porcellana, fortuna).
- Uno alla volta segue il giocatore, sulla mappa e nelle epoche; si sceglie in SETTINGS > PALS. Tutti lo vedono.
- Crescono fino al livello 10: un lancio è un passo, un PERFECT due, e il livello N ne chiede 15 x N (675 in tutto). A ogni livello il bonus sale, la creatura diventa più grande e fa festa. Dal livello 1 al 10: soldi da +5% a +42%, fortuna da +4% a +52%, regali da +25% a +210%. La fortuna è scritta nella pagina delle probabilità.

## Treno del Tempo (W3)

- Una ferrovia sospesa gira attorno alla mappa, tra i musei e le scene d'epoca giganti: 64 secondi a giro, 9 di fermata alla stazione tra il primo museo e il secondo. Tutti vedono lo stesso treno, perché segue l'orologio del server.
- Si sale dalla stazione o da FLOORS > TIME TRAIN, in qualunque momento: ci si siede al primo posto libero (24), accanto agli amici. In alto compaiono nome e anni dell'epoca che si costeggia. HOP OFF o B per scendere alla stazione.
- Solo divertimento e panorama: nessun premio, quindi nessun controllo sul server.

## Giganti all'orizzonte (W5)

- Due dinosauri dal collo lungo e due mammut, ognuno con il suo cucciolo, camminano dietro le scene d'epoca. In cielo nuotano una balena di stelle e la sua balenottera. Anche loro seguono l'orologio del server.

## Scambi

- Un reperto passa intero, con taglia, segno e copie. Da 1 a 4 per lato, e servono entrambi i lati: niente regali, che sono il trucco più comune contro i più piccoli.
- Si riceve solo ciò che si potrebbe già lanciare (epoca raggiunta): nessuno salta il gioco.
- Ogni modifica annulla i "pronto". Dopo due "pronto" passano 4 secondi in cui chiunque può fermare tutto.
- Su ogni casella c'è quanto rende. Un rifiuto blocca nuove richieste per 60 secondi.
- Registro (DataStore `Trades`): una riga per scambio con esito, ora e reperti dati. Prima si scrive l'intenzione nei due salvataggi, poi la riga decide, poi i reperti si spostano. Se il server cade in un punto qualsiasi, al rientro ognuno legge la riga e i due musei tornano d'accordo: niente doppioni né perdite.
- Storico: dalla finestra TRADE si rivedono gli ultimi 20 scambi, uno per pagina, con chi, quando e cosa. Resta dopo la rinascita.
- Attivi solo per chi può scambiare secondo le regole Roblox (`IsPaidItemTradingAllowed`).

## Aspetto e spettacolo

Riferimento di qualità: *Throw An Egg Into Space*. Mondo, storia e animazioni sono originali.

- Oggetti: loto di luce, clessidra, carillon, corona, faro, farfalla meccanica, mongolfiera, spada nella roccia, maschera, mondo sotto vetro, trenino a vapore, giostra delle lune, veliero in bottiglia, planetario, lampada magica, cucciolo di drago. Ognuno ha 8 reperti disegnati uno per uno (144 modelli, con pezzi che girano, battono le ali e galleggiano).
- Portale del Tempo: tre anelli di marmo, oro e lune con un vortice dentro, su una scalinata con ingranaggi, obelischi e rocce sospese. Si gira sempre verso chi guarda; quando inghiotte un oggetto gli anelli rimbalzano e corrono.
- Museo di marmo: colonne, uno stendardo per epoca, un piedistallo diverso per ogni segno del tempo (marmo, ambra, cristallo, cosmico, paradosso, eclissi). Cresce con le rinascite: 1 architravi, 2 stelle sulle colonne, 3 arco del sole, 4 e 5 rotonde di vetro.
- Mondo: undici epoche giganti all'orizzonte, piazza con prato a scacchi, torri dell'orologio, fontane, bancarelle, alberi, lampioni e lucine. Dietro ogni pedana due tabelloni: classifica globale e reperti più rari del server (`src/client/Boards.luau`).
- Sopra la testa di ognuno il titolo scelto o quello del suo record, da TIME TOURIST a ECLIPSE KEEPER, e dietro un nastro che cambia con le rinascite (`src/client/Crowd.luau`). Il reperto che atterra spacca il pavimento.
- La mira (`src/client/Aim.luau`) si apre solo con THROW: sparisce tutto il resto, il personaggio va sulla sua pedana con l'oggetto sopra la testa, la camera gli va alle spalle, traiettoria e squarcio prendono il colore dell'epoca puntata. Si lancia toccando ovunque, la X (o Q) torna indietro.
- La colonna (`src/client/PowerBar.luau`) è un termometro d'oro con lampadine che si rincorrono: rosso in basso, verde in alto, fascia d'oro PERFECT e striscia iridescente FRAME in cima; il cursore è una gemma che lascia scie e ticchetta più acuto salendo. Al tocco: anello, scintille, verdetto a tutto schermo.
- La Clessidra (`Hourglass.luau`, `Training.luau`): pioggia dal cielo la prima volta, peso sulle gambe, volo, ripresa con rimbalzo, sabbia che gira attorno a chi si allena e gli entra nel petto; camera di tre quarti con un'orbita lenta che nella frenesia scende e si avvicina.
- Ogni lancio è una scena (`src/client/Cinematic.luau`): caricamento con luce risucchiata nell'oggetto → scatto delle braccia e onda d'urto → volo con doppia elica, rallentatore davanti allo squarcio e tuffo → viaggio nel tempo (`src/client/Trip.luau`): si corre sul fiume degli anni, ogni epoca ha il suo cielo e sorge da terra gigante al passaggio, a ogni porta l'oggetto invecchia e prende la forma di quell'epoca, sfere da prendere al volo, poi il rallentatore e l'anello d'ingranaggi che va in pezzi → palco con la rivelazione della sua rarità, mentre il conto "1 IN N" sale e cambia parole (GOOD TIMES, TIME OF YOUR LIFE, ONCE IN A CENTURY, ONCE IN A MILLENNIUM, ONCE IN ALL OF TIME) → esplosione di colore con nome e rarità, il reperto cresce un gradino per taglia con le stelline attorno → caduta dal cielo nel museo dentro una colonna di luce, con i vicini che saltano a onda. Telefoni e controller vibrano nei momenti forti. Durata secondo epoca e rarità, meno di 2,6 secondi per un doppione (intera se è 1 su 100 o più raro, o se il lancio è LUCKY), così la ripetizione non annoia. I tempi stanno in `Config.show`, uguali per server e client.
- La rivelazione cambia con la rarità (`src/client/Reveals.luau`, `Config.revealsByMark`); dove sono più d'una si alternano secondo il reperto:

| Rarità | Rivelazione | Colpo di scena |
| --- | --- | --- |
| Plain | Bozzolo di sabbia: la tempesta si chiude in un uovo che si crepa | 1,55 s |
| Amber | Goccia d'ambra: il miele intrappola il reperto e scoppia in schegge, o Origami: la carta si piega da sola fino al reperto | 2,3-2,6 s |
| Crystal | Geode che cresce, batte tre volte e va in pezzi al rallentatore, Caleidoscopio che si apre come un fiore, o Orologio a cucù gigante | 2,4-2,8 s |
| Cosmic | Buco nero e supernova, Costellazione disegnata da una cometa con le stelle del reperto, o Onda di Atlantide | 3-3,2 s |
| Paradox | Lo schermo va in frantumi, Mezzanotte con dodici reliquie che si fondono, o Fenice che rinasce dalla cenere | 3-3,4 s |
| Eclipse | Eclissi totale: il sole si spegne su tutto il server e torna con l'anello di diamante | 4,2 s |
| Colossal | La caduta del gigante su una cittadina (se il segno non è Cosmic o più raro) | 1,9 s |
| Doppione | Lampo di schegge | 0,25 s |

- **Schiusa** (`src/client/Births.luau`, durata in `Config.show.hatch`): dopo la rivelazione il reperto diventa creatura. Una scena per ogni rarità (la più alta fra taglia e segno), e fino a quel momento non si vede chi nascerà:

| Rarità | Schiusa | Dura |
| --- | --- | --- |
| 1 | Polvere: il reperto si affloscia in un mucchio che respira, e la creatura ne esce impastandosi | 1,8 s |
| 2 | Clessidra: si macina nell'ampolla alta e la sabbia che scende la modella | 2,6 s |
| 3 | Riavvolgimento: scoppia, le schegge si fermano in aria, il tempo torna indietro e si ricompongono in lei | 3 s |
| 4 | Una vita in tre secondi: nasce cucciolo e cresce a ogni giro fra i suoi echi | 3,6 s |
| 5 | L'incontro: da due portali arrivano lei del passato e lei del futuro, e si fondono | 4,2 s |
| 6 | Clessidra eterna: si capovolge due volte, buio, due occhi aperti, il vetro esplode | 5,5 s |

- **Falso finale** (`Config.show.twist`, solo rarità 5 e 6): nasce una creatura qualunque, sembra finita, il tempo si ferma. "TIME CHANGED ITS MIND.": la scena si riavvolge e comincia la schiusa vera. È solo scena: il sorteggio è già deciso, e la carta mostrata alla fine è quella giusta.
- **1 IN N**. Le nove soglie di `Config.odds` dipendono solo dal numero che si legge. I rulli salgono durante la schiusa vera, si fermano alla nascita e brillano prima di volare verso il Libro. Il conto va da 0,44 a 9 secondi, sovrapposto alla scena. Un tocco, E, A o R2 salta la coda dopo il colpo. I doppioni comuni restano brevi.
- Da un milione le cifre si forgiano sul palco. Ai gradi successivi si aprono sulle epoche, si ricompongono da mille frammenti e al miliardo accendono le dodici ore. In piazza si vede una colonna col numero sul piedistallo. Prova locale con `Cinematic.preview(3333333)`.
- Notizia: atterrato il reperto, uno striscione d'oro con i raggi e una pioggia di stelle ne dice nome e rarità; da 1 su 1.000 lo vede tutto il server.
- AUTO: mira e lancia da solo in un istante a caso, quindi senza cercare il PERFECT. Il server lo tratta come ogni altro lancio.
- COLOSSAL o 1 su 1.000: raggi arcobaleno, coriandoli a raffica, colonna di luce sul reperto.
- I reperti saltellano e mostrano quanto rendono. I tasti si gonfiano, si schiacciano e suonano; comprare, rinascere e non avere soldi hanno ognuno la sua risposta.
- Suoni: composti per il gioco, tutti in do maggiore così stanno bene insieme (`lavoro/suoni`, id in `src/client/Sound.luau`). La musica è una sola per tutto il gioco.
- Chi attiva "riduci movimento" in Roblox non ha scosse né cambi di campo visivo.
- Colori accesi ovunque: `Vivid.luau` satura ogni pezzo costruito, il mondo ha saturazione +0,4 e nessuna scena spegne i colori. Acceso non vuol dire abbagliante: niente neon in più e niente lampi bianchi.

### Lingue

- Ogni giocatore legge il gioco nella lingua del suo Roblox: 45 lingue oltre all'inglese. Roblox traduce da solo ogni scritta che trova nella tabella `src/lingue/Texts.csv`, che viaggia dentro il gioco: nessun interruttore da accendere. Chi non ha la sua lingua in tabella legge l'inglese.
- Le frasi stanno in `lingue/frasi.luau` (nomi presi dalla configurazione) e `lingue/testi.luau` (scritte nel codice). Una frase nuova si aggiunge lì, poi `python3 lingue/traduci.py`: traduce solo ciò che manca e riscrive la tabella. Le correzioni a mano si fanno in `lingue/tradotte/*.json` e restano. `tests/lingue.luau` controlla che non manchi niente. L'italiano è riletto a mano, le altre lingue no.
- `{1}` è un pezzo che cambia (numero o nome): se è a sua volta in elenco si traduce anche lui. Le scritte che entrano lettera per lettera (`Ui.letters`) si traducono intere prima di spezzarle; arabo, hindi e thai non si spezzano. I nomi dei giocatori non si traducono.

### Schermata di casa

- A prova di bambino: a sinistra tre tasti grandi (BOOK, PETS, MENU), in basso TRAIN, THROW! e AUTO. Il negozio sta in alto nel MENU. Le altre azioni sono nella griglia di MENU, che si illumina quando dentro qualcosa aspetta. **Il centro dello schermo resta sempre libero**: in alto una riga per l'evento e, sotto, gli avvisi piccoli per 2 secondi; sopra THROW la striscia dell'epoca; a destra la faccia del visitatore con il tempo che resta (il testo solo se la si tocca).
- Tre numeri soli: soldi, soldi al secondo (con l'aiuto degli amici) e Forza. Un messaggio alla volta: con un avviso in vista il suggerimento tace.

### Colori

- Accesi e puliti: erba verde brillante, viola, oro, turchese, corallo; niente grigi e niente pastelli slavati nelle superfici grandi. Accesi vuol dire saturi, non luminosi: il bianco che abbaglia resta vietato (sotto, Luci).

### Luci

- Il pubblico gioca dal telefono: quello che conta (reperto, scritte, oggetto in volo) si deve vedere sempre. Sole, esposizione e bagliore stanno in `default.project.json`: un bianco pieno al sole non deve mai arrivare a coprire i pezzi vicini.
- Ogni pezzo Neon passa da `src/shared/Glow.luau`, che smorza i colori chiari. I lampi a tutto schermo (`Overlay.flash`) non coprono mai più del 38% della scena.
- Pavimenti in marmo in penombra, non bianchi.

### Regia

Ogni scena passa da `Cinematic.shoot(frame, fov, focus)`, e lì dall'obiettivo (`src/client/Lens.luau`): respiro a mano, inclinazione in curva, scia di movimento, fuoco sul soggetto, colore. Gli stacchi li riconosce da solo e li nasconde in un colpo di sfocato. Grafica leggera: niente sfocature. Movimento ridotto: camera ferma, niente scie.

- **Lancio**: scatto, inseguimento, giro di profilo al rallentatore col Portale sullo sfondo, tuffo.
- **Viaggio**: quattro riprese a rotazione (di lato, rasoterra, dall'alto, di profilo), corsa che accelera a ogni porta; davanti all'anello effetto vertigine, poi le schegge galleggiano (`Config.show.new.breach`).
- **Ritorno**: un respiro sospeso nel punto più lontano con le schegge che tornano a comporre l'anello, poi lo strappo; la camera indietreggia davanti al reperto in ombra e il mondo si allontana come un film riavvolto (`Config.show.new.back`).
- **Rivelazione**: colori spenti e quadro stretto; per i rari stacco al nero con una lama di luce; al colpo i colori si riaccendono, fermo immagine, vertigine. Attorno al reperto danzano pezzi della materia da cui è uscito (`DANCES` in `Cinematic.luau`): un giro diverso per ogni rivelazione. All'uscita il reperto schizza in alto e nella scena dopo la creatura cade sul nido del recinto.
- **Momenti** (`src/client/Moments.luau`): ingresso dall'alto del Portale (si interrompe appena si tocca qualcosa). Rinascita: dentro a una clessidra i cui granelli risalgono mentre il sole corre all'indietro, poi pioggia d'oro sul museo. Portale del Futuro: cala la notte e tessere di luce salgono da terra a costruirlo.
- **Gesti** (`src/client/Flair.luau`): ogni conquista ha il suo, con un'attesa, un colpo e una coda. Braccio più forte: nastri che salgono al pugno. Oggetto nuovo: cade dal cielo, rimbalza e salta in tasca. Epoca premiata: scala di anelli e colonna di tessere. Codice: pioggia di monete. Visitatori: un giro di sabbia li porta e li riprende. Compagni: planano a spirale, crescono accucciandosi. Officina: tre colpi con tre inquadrature e scintille che rimbalzano, sabbia che riempie la capsula, luce che filtra dallo scavo. Scambio riuscito: le due carte si incrociano in volo.
- **Finestre** (`DOORS` in `Ui.luau`): ognuna entra dalla sua parte e col suo passo, il contenuto arriva a cascata in meno di mezzo secondo; ogni tasto fa un'onda (`Ui.wave`), ogni successo scintille (`Ui.sparks`). Movimento ridotto: niente di tutto questo.
- **Titoli** (`Ui.letters`): lettera per lettera, tre entrate: `drop`, `slam`, `unfold`.

### Schermata di caricamento

`src/first/Loading.client.luau`, in ReplicatedFirst: un orologio che corre all'indietro in un tunnel del tempo, con i tesori che ci cadono dentro e le epoche che passano mentre la barra sale. La percentuale conta i pezzi davvero arrivati: modelli replicati dal server, ogni mesh che serve per cominciare e ogni suono scaricati (chi fallisce si riprova una volta), partita pronta. Gli oggetti delle epoche dopo la prima arrivano mentre si gioca, poche richieste alla volta. Se ne va solo al 100%; il gioco sotto resta fermo e coperto. Se per 30 secondi non arriva più nemmeno un pezzo compare PLAY NOW, così una rete rotta non chiude fuori nessuno.

## Modelli 3D

- Si disegnano in `art/*.mjs` (three.js). `cd art && npm i && node build.mjs` scrive i `.glb` da caricare, `src/shared/Meshes.luau` (misure, colori, movimenti, stelle) e le copie finte per i test in `tests/assets`.
- `art/assets.json` tiene gli id caricati su Roblox. Un `.glb` cambiato è un asset nuovo: si carica solo col sì dell'utente, poi si aggiorna l'id e si rigenera.
- All'avvio `src/server/Assets.luau` li carica, li raddrizza con quattro tacche di misura e li mette in ReplicatedStorage. Se un modello non arriva, al suo posto ci sono blocchi colorati: il gioco va avanti.
- Colori e materiali li mette il codice, quindi un reperto d'ambra o di cristallo usa la stessa mesh. `src/client/Alive.luau` muove solo i pezzi vicini.

## Dispositivi

PC, tablet, telefono e console alla pari: interfaccia in proporzione allo schermo, solo orizzontale su mobile.

| Azione | Tocco | Tastiera | Controller |
| --- | --- | --- | --- |
| Mirare, lanciare, prendere le sfere | dito | E | R2 (durante mira e viaggio anche A) |
| Clessidra | TRAIN | R | freccia giù e A |
| Granello d'oro | dito | E | R2 o A |
| Tornare indietro, chiudere, fermare AUTO e la Clessidra | X, STOP | Q | B |
| Lancio d'oro | tasto | G | Y |
| AUTO | tasto | clic | L2 |
| I miei tesori | tasto | clic | L1 |
| Cambiare pagina in una finestra | linguetta | clic | L1 e R1 |
| Andare sui tasti dello schermo | - | - | frecce (ognuna dalla sua parte), oppure B da fermi |
| Ascensore e officina | tocco | F | X |

- Con il controller (`src/client/Pad.luau`) la levetta cammina sempre a casa; nelle finestre la scelta non esce mai dalla finestra, non si perde quando la pagina si ridisegna e alla chiusura torna sul tasto di prima. La levetta destra scorre le liste.
- Un telecomando della TV ha solo frecce, tasto centrale (A) e indietro (B): basta per arrivare a tutto.
- I tasti disegnati sullo schermo (`Ui.keycap`) sono quelli del controller collegato, Xbox o PlayStation: li sceglie Roblox. Con il tocco spariscono.
- Sui televisori (`DisplaySize.Large`) il bordo dello schermo resta libero per il 2,5% da ogni lato (`Ui.screen`).
- Fluidità: se per due misure di 5 secondi il gioco sta sotto 26 fotogrammi al secondo, passa da solo alla grafica leggera e lo dice; si cambia in SETTINGS (`Alive.luau`). I modelli animati si spostano tutti insieme (`BulkMoveTo`), il Portale si ferma quando è alle spalle.
- Per comparire sulle console servono la spunta "console" (già attiva) e il questionario sui contenuti compilato in Creator Hub.

## Cosa prende e cosa no da *Throw An Egg Into Space*

- Presi come principi: ogni lancio è una lotteria con un "1 in N" da raccontare, la fortuna si vede, c'è sempre un traguardo vicino, un motivo quotidiano.
- Preso come meccanica, su richiesta: ci si potenzia da soli con un gesto che si ripete, si lancia senza sapere dove si arriva, striscia sottilissima in cima. Da noi il gesto è la Clessidra, il viaggio è nel tempo e si torna indietro.

## Gioco di prova su Roblox

Privato, creato il 24/12/2026: universo `10793933079`, place `130249087637231`. Si aggiorna con `PATCH https://apis.roblox.com/assets/v1/assets/<place>` (chiave Open Cloud nell'ambiente) a ogni modifica finita. Nome e 6 giocatori per server impostati; la descrizione è vuota.

## Questionario sui contenuti (prima di rendere pubblico il gioco)

Lo compila il proprietario in Creator Hub → Publish settings → Content ratings, a gioco finito (deciso il 25/12/2026). Le console lo richiedono.
Risposte per la versione attuale, da rivedere con ciò che si aggiunge (acquisti in Robux, server privati):

- Tipo: Game.
- Sì: *scary elements*, "not often" (teschi, kraken e draghi da cartone, eclissi); i giocatori comunicano (chat di Roblox); si può bloccare, segnalare, e la chat è moderata (funzioni di Roblox).
- Quando esistono i prodotti in Robux diventano sì: acquisti digitali; oggetti casuali a pagamento (lanci in più, fortuna x2, lanci d'oro della Premium; probabilità sempre in vista e niente vendita dove è vietato).
- No: violenza, sangue, gore, *horrifying elements*, sesso, azzardo, parolacce, alcol e droghe, umorismo volgare, acquisti digitali, oggetti casuali a pagamento, premi in denaro o NFT, limite ai soli amici, posizione reale, simboli e crimini, social hangout, creazione libera, temi delicati, contenuti da altri giochi, IA generativa nel gioco, condivisione di contenuti, feed continuo.
