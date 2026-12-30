# La scoperta del pet: regia

In un respiro: la rete ha pescato una **Capsula del tempo**. Dentro c'è qualcuno. A ogni rintocco la capsula può **evolversi**, e con lei
tutto il mondo intorno. Il giocatore spera: "ancora uno!". Quando non evolve più, si apre, e il pet entra in scena da protagonista.

La rarità si legge senza parole: più rintocchi, capsula più preziosa, mondo più ricco, numero più grande, pet più grande.

## Difetti da non rifare
Sfondo piatto a raggi uguale per tutti; linee della rete ovunque; pet a pezzi o senza la sua texture; cifre da sveglia; pet piccolo,
scuro, coperto dal nome; nero pieno per mezzo secondo; quattro scritte diverse una dopo l'altra.

## Le sei ere della capsula (rank 1-6 = Config.marks)
| rank | capsula | mondo che sale intorno al palco | luce |
|---|---|---|---|
| 1 Plain | ottone e legno, oblò, quadrante, ghiera a ingranaggi | bottega dell'orologiaio: ingranaggi giganti che girano | miele caldo |
| 2 Amber | ambra lucida con foglia dentro, artigli d'oro | favi e gocce d'ambra, felci preistoriche | arancio e turchese |
| 3 Crystal | cristallo sfaccettato, montatura d'argento | grotta di cristalli che spuntano in sequenza | ciano e rosa |
| 4 Cosmic | sfera di nebulosa con anelli planetari | pianeti, lune, archi di stelle | viola e blu |
| 5 Paradox | due metà sfasate, magenta e verde acqua, che non combaciano | orologi sciolti, scale capovolte, specchi | magenta e ciano |
| 6 Eclipse | sole nero con corona d'oro, ali di lancette | tempio d'oro sotto un'eclissi enorme | oro su indaco |

## La sequenza (rank r)
1. **Arrivo** (0-0,9 s): la capsula di rank 1 cade dal cielo, chiusa nella rete, schianta sul palco con schiacciamento; la rete scivola giù e
   svanisce. Camera bassa, vicina: la capsula riempie il 55% dell'altezza. Mai nero.
2. **Rintocchi**: r-1 evoluzioni. Ognuna: le lancette corrono, la capsula si stringe (anticipo), colpo, guscio nuovo che si compone con uno
   scatto e rimbalzo; nello stesso istante il mondo vecchio sprofonda e il nuovo sale a onda dal centro. Ogni colpo più forte del precedente
   (suono più alto, camera che arretra di un passo). Prima di ogni rintocco lo stesso tremito, anche prima di quello a vuoto: non si deve capire.
3. **Falso finale** (rank 5-6, `twist`): la capsula di rank 1 comincia ad aprirsi, si vede una sagoma; il tempo si ferma, tutto torna indietro,
   e parte la corsa delle evoluzioni. Una sola scritta: TIME CHANGED ITS MIND.
4. **Apertura**: silenzio di 0,25 s, luce dalle fessure, i due gusci si spalancano come petali, colonna di luce e pezzi del guscio che volano.
   Dentro la luce la sagoma intera del pet (una tinta sola, mai a pezzi), poi in 0,2 s prende i suoi colori veri.
5. **Entrata**: il pet salta fuori verso la camera, atterra, schiaccia, si scrolla, ti nota, festeggia (la recita che c'è già in `stage`).
   Rank 4: atterra e fa un'onda che accende il mondo. Rank 5: per un attimo arrivano tre echi di sé che si fondono. Rank 6: scende
   dall'eclissi con le ali di lancette aperte dietro e il tempio che si illumina colonna per colonna.
6. **Il numero**: cifre 3D vere, cicciotte e lucide, per tutte le rarità. "1 IN" e poi le cifre cadono una alla volta da sinistra a destra, ognuna
   con un colpo e un rimbalzo; l'ultima è la più forte. Il contatore 2D resta solo finché non arrivano le cifre 3D, poi sparisce: mai due numeri.
   Grado (Config.odds) → misura e materia: bianco panna; verde menta; ciano; arancio; viola; oro; oro rosa; turchese e oro; arcobaleno che scorre.
   Dal milione in su le cifre fanno tremare il palco; dal miliardo orbitano stelle e ingranaggi e il cielo cambia colore.
7. **Ritratto** (il fotogramma da mandare agli amici): pet 45% (rank 1) → 62% (rank 6) dell'altezza, illuminato davanti e con bordo di luce del suo
   colore; numero 3D sopra la testa; nome e segno in basso, piccoli, mai sul muso. Mondo dietro, più scuro e meno saturo del pet.

## Paletti
- Durate: totale non più lungo di adesso per ogni grado (`Rules.show`); doppioni (`copy`) rapidi come ora. Salto (`skip`) sempre valido.
- Movimento ridotto (`Ui.calm()`) e dispositivi leggeri (`Alive.light`): stessa storia, metà pezzi, niente scosse né lampi.
- Colori vivi e saturi, niente lampi bianchi a tutto schermo. Neon solo in piccoli accenti.
- Il telefono in verticale e in orizzontale vede tutto: pet, numero e nome.

## Il contratto dei pezzi (nomi delle mesh, origine e misure in stud, +Z verso la camera, Y in su)
Gruppo `capsule`, r da 1 a 6, chiusa sta in una sfera di raggio 3 col centro nell'origine:
`cap{r}_top`, `cap{r}_bottom` (combaciano a y=0; origine nel centro della sfera), `cap{r}_core` (quadrante o gemma davanti),
`cap{r}_ring` (ghiera che gira attorno a Y o a Z), `cap{r}_wing` (solo r=4,5,6: anelli, metà sfasata, ali di lancette).
`hand_a`, `hand_b`: le lancette, lunghe 1,8, origine nel perno. `shard_1..3`: schegge di guscio larghe 1.
Gruppo `glyph`: `d0`…`d9`, `dcomma`, `dtext` ("1 IN" in un pezzo solo). Cifre alte 1, spesse 0,35, origine al centro della base, larghezza
naturale, smusso rotondo, texture in scala di grigi chiari (ombre e riflesso dipinti) così il colore lo dà il codice.
Gruppo `world`, r da 1 a 6: `w{r}_a`, `w{r}_b`, `w{r}_c`, `w{r}_d` pezzi da ripetere attorno al palco (origine alla base, alti 4-12),
`w{r}_hero` il pezzo grande dietro (largo 26-34, alto 18-24, origine alla base al centro). `pod`: il palco nuovo, raggio 11, faccia sopra a y=0.
Budget: capsula ≤ 6.000 triangoli per rank, cifra ≤ 700, w ≤ 1.500, hero ≤ 6.000, pod ≤ 5.000. Una texture per rank (1024), una per le cifre (512).
