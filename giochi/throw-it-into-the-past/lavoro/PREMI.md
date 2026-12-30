# Premi per chi gioca (chiesti il 29/12/2026)

Ricerca: pacchetto Engagement Rewards e guida Season Pass di Roblox (minuti di gioco, serie di giorni, missioni che alimentano il pass, niente finestra che si apre da sola), regole sugli oggetti casuali a pagamento (una ruota pagata in Robux è un oggetto casuale a pagamento). I dati dei colleghi sulle serie sono contrastanti: contano di più i premi dentro la sessione. Quindi: tanti premi mentre si gioca, serie che perdona, ruota mai in vendita.

Un tasto solo in casa, **GIFTS**, col conto alla rovescia vero o "CLAIM!". Finestra con quattro schede: **FREE GIFTS, DAILY, WHEEL, SEASON PASS**. Mai aperta da sola.

## FREE GIFTS: minuti giocati oggi

- 8 regali a 2, 5, 10, 15, 25, 35, 45, 60 minuti. I minuti si sommano fra le sessioni dello stesso giorno (UTC): chi esce non perde nulla. Dopo un'ora basta così: nessun premio per restare di più.
- Crescono: soldi (minuti del proprio guadagno), lanci d'oro, potenziamento soldi, l'ultimo un **giro di ruota in più**.
- Ciascuno si ritira con un tocco, o tutti con CLAIM ALL. Tempo contato dal server.

## DAILY: 7 giorni

- Un premio al giorno, sempre più grande; il settimo è lo **scrigno del settimo giorno**: premio grande garantito e in più la possibilità di una scia esclusiva, con la probabilità scritta; garantita entro il quarto scrigno. Chi ce l'ha già riceve lanci d'oro.
- Prende il posto dei lanci d'oro automatici di ogni giorno (mai meno di prima).
- **Perdona**: saltare un giorno non azzera; saltarne due o più riporta al primo. Poi ricomincia da capo, con lo scrigno di nuovo in fondo.

## WHEEL: un giro gratis al giorno

- 8 spicchi con la probabilità scritta sopra ciascuno; somma 100%. Il server estrae, la ruota si ferma lì. Suspense breve (4 secondi), si salta con un tocco, `Ui.calm()` senza rotazione.
- Solo giri gratis: quello del giorno, quello dei 60 minuti e quello del terzo giorno. **Nessun giro in Robux.**

## SEASON PASS

- È la stagione che c'è già, resa visibile: fila gratis e fila Premium affiancate, 10 tappe, premi da ritirare con CLAIM o CLAIM ALL. Anche le missioni del giorno danno punti. A fine mese ciò che non è stato ritirato arriva da solo.
- Premium resta `asset = 0` (SOON): nessun prodotto creato.

## QUESTS

- **CLAIM ALL** in alto, verde, visibile solo con almeno 2 premi pronti.

## Regole tecniche

Server decide tutto; premi già esistenti (`golden`, `cash`, `boost`, `trail`); una sola funzione che consegna; i premi di una giornata intera valgono al massimo 90 minuti del proprio guadagno. Contratto:

    save.presents = { day, seconds, taken (bit), streak, claimedDay, spins, wheelDay, chests }
    Rules.playGift(save, index): "taken" | "ready" | number (secondi che mancano)
    Rules.claimPlayGifts(save, index?): { Prize }          -- senza index: tutti i pronti
    Rules.streakDay(save, today): (number, boolean)        -- giorno 1-7, si può ritirare
    Rules.claimStreak(save, today, roll): { Prize }
    Rules.spins(save, today): number
    Rules.spin(save, today, roll): (number?, Prize?)       -- lo spicchio e il premio
    Rules.claimAll(save): number                           -- traguardi ritirati
    Rules.claimSeason(save, tier?, premium?): { Prize }
    Config.gifts = { play = {{ seconds, prize }}, streak = { Prize }, chest = {...}, wheel = {{ prize, weight }} }
    Net.Gift   client -> server: ("play", index?) ("streak") ("spin") ("season", tier?, premium?) ("quests")
               server -> client: ("spin", spicchio, premio) o (quale, { premi })

Il client aggiunge a `presents.seconds` il tempo passato dall'ultimo stato ricevuto.
