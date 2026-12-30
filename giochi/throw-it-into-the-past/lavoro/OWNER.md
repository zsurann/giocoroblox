# Pannello del creatore (chiesto il 29/12/2026)

"Voglio l'owner panel esattamente così": il video è riassunto in fotogrammi. Stessa disposizione, stessi colori, stesse funzioni, con le nostre icone e il nostro gioco. Testi e nomi del nostro gioco, mai quelli dell'altro. Niente ingranaggi: dove il video li ha, clessidra o globo.

## Forma

- **Testata rossa** lucida con riflesso obliquo, bordo scuro spesso, corona d'oro, titolo grande **OWNER PANEL**, cartellino azzurro col ruolo (OWNER o ADMIN), tasto largo **THIS SERVER** (turchese) / **ALL SERVERS** (arancio con gemma), X rossa quadrata.
- **Colonna a sinistra**: 14 linguette piene, ognuna di un colore e con l'icona che sporge a sinistra; quella aperta è verde acceso col bordo bianco.
- **Corpo** grigio-blu scuro, riquadri appena più chiari con titolo giallo, campi quasi neri, barra di scorrimento a destra.
- **In fondo** una riga gialla con l'esito dell'ultima azione, preceduta dal cartellino THIS SERVER o ALL SERVERS.
- Tasti: verde fa, rosso ferma o toglie, arancio avvia per tutti.

## Schede

| Scheda | Colore | Cosa fa |
| --- | --- | --- |
| PLAYERS | azzurro | elenco con faccia; go, bring, freeze, kick, ban, regali, **GIVE PASS**, reset |
| BUFFS | arancio | carte gialle, sotto |
| VFX | rosa-rosso | coriandoli, fuochi, eclissi, pioggia di stelle: gli effetti che il gioco ha già |
| EVENTS | viola | avvia o ferma gli eventi del gioco |
| MESSAGES | verde | GLOBAL MESSAGE (testo, SHOW AS: BANNER, CHAT, BANNER + CHAT; 6 colori; SECONDS) e COUNTDOWN (testo, secondi) |
| WORLD | arancio | gravità, velocità, riavvio con avviso, aggiornamento |
| LOGS | viola | ultime 100 azioni: chi, cosa, quando, dove |
| ADMINS | rosa | aggiunge o toglie aiutanti per nome |
| ECONOMY | arancio | dà soldi, Forza, lanci d'oro a uno o a tutti |
| LOOKUP | rosso | cerca un giocatore per nome: salvataggio in sintesi, pass, ultimi acquisti |
| CODES | turchese | elenco codici, quante volte usati, accendi e spegni |
| FEEDBACK | verde | messaggi dei giocatori, filtrati |
| REVENUE | verde | Robux incassati oggi, 7 giorni, totale, per articolo |
| PERF | turchese | giocatori, tempo di attività, memoria, battito del server |

**BUFFS**: in alto cartellino del raggio, STOP ALL, MINUTES. Una carta gialla ciascuno: icona, nome, spiegazione corta col massimo, stato (OFF o "RUNNING x2 14:59 · nome (ALL)" in verde), tasti rapidi col scelto bordato di bianco, campo libero, START, STOP.
CASH RUSH (x2 x5 x10 x50, max 100) · FORCE FRENZY (x2 x5 x10 x25, max 100) · LUCKY CATCHES (x2 x3 x5 x10, max 100) · MARK CHANCE (x2 x3 x5 x10, max 20) · SIZE CHANCE (x2 x3 x5 x10, max 20). Minuti da 1 a 120.

**In gioco**: all'avvio striscione con faccia, "[OWNER] nome: x2 LUCK for 15 min!" nei colori del video e riga in chat. In piazza, finché dura, un fascio di luce colorato con sopra "LUCK X2", chi l'ha acceso e il tempo che resta. Sullo schermo una sola icona piccola col tempo; toccandola si va al fascio.

## Regole

- Tutto deciso e controllato dal server. Chi non è OWNER o ADMIN non riceve nemmeno i dati.
- ADMIN può solo: messaggi, effetti, kick, freeze, go, bring, nel **proprio** server. Mai soldi, pass, fortuna, ban, reset, codici, incassi, altri admin.
- ALL SERVERS: MessagingService per i server aperti e MemoryStore con scadenza per quelli che si aprono dopo. Un messaggio perso o doppio non raddoppia nulla.
- Azioni gravi (ban, reset, wipe, riavvio, tutto ciò che va a ALL SERVERS con più di x10) chiedono una conferma che dice a chi e quanto.
- Testi scritti a mano filtrati da Roblox prima di mostrarli. Limite di frequenza su tutto.
- I moltiplicatori del pannello si moltiplicano con quelli dei giocatori ma non cambiano mai i salvataggi; le probabilità mostrate restano quelle vere anche mentre un potenziamento è acceso.
- Funziona su telefono, tablet, PC e controller. Nessuna scheda finta: se un dato non c'è, lo dice.
