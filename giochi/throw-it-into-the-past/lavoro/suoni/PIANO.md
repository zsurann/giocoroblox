# Piano sonoro

**Identità.** Orologi, ingranaggi di legno, bolle di tempo, campane calde, elastico: morbido, tondo, ricco.
**Tonalità.** Do maggiore (pentatonico per scintille e giri), così suoni insieme non stonano.
**Livelli** (finestra di 200 ms, picco sotto -1,6 dBFS): tasti -19, azioni -16, premi -14, eventi -12,5; ambiente -18 RMS sotto la musica (-19).
**Gerarchia.** Tasti piccoli; monete e premi golosi; lancio, scoperta e TIME CHAOS a strati (attacco, corpo, basso con armoniche per il telefono, coda). Più il pet è raro, più il suono è lungo, alto e pieno (birth1-6).

| Evento | Strati | Fonte |
|---|---|---|
| Tasti (click, open, page...) | marimba + legnetto, varianti a rotazione | FluidR3 + CC0 |
| Monete, acquisto, premi | celesta/campanelli + legno + tintinnio | FluidR3 + CC0 |
| Capsula: arrive, grade, hatch, stop, rewind | legno, ottoni, arpa, ingranaggi | FluidR3 + CC0 + sintesi |
| Cifre (digit, digitlast) | bolla + xilofono; colpo + campana | FluidR3 + CC0 + sintesi |
| Nascite birth1-6 | fanfara che cresce, +scintille, +timpani, +ottoni, +coro, +botto | FluidR3 + CC0 |
| Ruota (prize), Owner (crown), TIME CHAOS (chaos) | campane, arpa, coro, molle | FluidR3 + CC0 + sintesi |
| 18 ambienti | tappeto + aria o acqua + dettagli, 24 s senza stacco | FluidR3 + CC0 + sintesi |

Passa ciò che all'ascolto di Gemini prende almeno 8 in bellezza, adeguatezza e comodità; il resto resta quello di prima.

Rifare: `scarica.py`, poi `banca.py CARTELLA`, `ambiente.py CARTELLA` (serve `$CAMPIONI`; vedi `comune.py`).
