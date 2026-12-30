# Mappa viva (chiesta il 29/12/2026)

"Studia come i migliori giochi Roblox rendono vive le mappe: animazioni dell'ambiente, suoni, particelle, piccoli dettagli che reagiscono ai giocatori. Poi applica le stesse tecniche senza perdere fluidità."

## Cosa si è imparato

- **Mondo che si muove** (guida Roblox "Develop a moving world"): tanti movimenti piccoli e sfasati valgono più di uno grande.
- **Letto sonoro** (tutorial DevForum sull'audio d'ambiente): un fondo continuo per zona, più suoni brevi a caso. Lo stesso giro ripetuto uguale si sente e stanca.
- **Reazione**: erba che si piega dalla parte opposta al giocatore. Solo sul client, solo vicino, solo in vista.
- **Fluidità** (guida prestazioni Roblox): niente lavoro a ogni fotogramma per ogni oggetto, niente collisioni né ombre sui dettagli, oggetti riusati, niente sul server.

## Cosa si aggiunge

1. **Vento unico** per tutta la piazza, a raffiche lente: chiome, bandiere, lanterne e stendardi ondeggiano con lo stesso vento, ognuno col suo ritardo. Anche `workspace.GlobalWind`, così lo seguono le particelle.
2. **Erba e fiori che si scostano** quando passa un giocatore e tornano su con un rimbalzo; con un salto si alzano petali.
3. **Passi**: sbuffo leggero di erba, polvere o spruzzo secondo ciò che si calpesta, solo di corsa o all'atterraggio.
4. **Vita piccola**: farfalle che si posano e scappano, uccelli a terra che si alzano in volo quando ci si avvicina, pesci nella fontana che si raccolgono dove si guarda.
5. **Cose che rispondono**: lanterna che oscilla se la si sfiora, campana della torre che suona al tocco, creature nel recinto che si voltano verso chi passa, bancarella che sobbalza.
6. **Portale**: foglie e polvere vicino al portale vengono attirate dentro; quando qualcuno lancia, una folata piega l'erba di tutta la piazza verso di lui.
7. **Suoni**: letto di piazza (vento e uccellini), acqua alla fontana, ronzio del portale, letto diverso per ogni epoca a piedi; cinguettii, cigolii e fruscii a caso, mai due volte uguali di fila.

## Limiti di fluidità (obbligatori)

- Un solo aggiornamento per fotogramma per tutto, dentro i raggi e la scelta di `Alive`; spostamenti con `BulkMoveTo`. Fuori vista o lontano: zero lavoro.
- Al massimo 60 pezzi mossi insieme su PC, 24 col tocco, 0 con la grafica leggera (resta solo il suono). Costo sotto 0,5 ms a fotogramma su PC, misurato.
- Particelle: al massimo 120 vive insieme in tutto, 40 col tocco. Emettitori riusati.
- Suoni: al massimo 6 insieme, 3 col tocco; volumi delle impostazioni rispettati; muti durante lancio e cattura.
- Niente collisioni, ombre, tocchi o interrogazioni sui dettagli. Niente sul server, niente rete.
- `Ui.calm()`: niente raffiche né voli improvvisi. Mai un lampo, mai coprire centro dello schermo o tasti.
