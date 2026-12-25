# Da dove ripartire (aggiornato 25/12/2026, 08:30 UTC)

Autorizzazioni dell'utente (25/12/2026): ripartire da solo quando si azzera il limite di 5 ore di Claude, far ripartire Codex a ogni suo azzeramento e gestirlo senza chiedere, sempre fino al 95% settimanale e mai oltre. Pubblicare e fare il merge a ogni modifica finita e provata. Al risveglio l'utente vuole un riassunto: cosa è online e a che punto è Codex.

Online: vedi `git log` (ultima revisione nel messaggio di `publish.sh`).

## Fatto

E1 Vichinghi, G3 Compagni, W3 Treno, W5 Giganti, G5 Crepa nel tempo, G6 Stili, G7 Albero del Tempo, W4 Notte al museo, W2 Epoche a piedi (codice in `Visit.luau`, `Lands.luau`; i modelli `land_*`, `grow_*`, `nook_*`, `shard` li fa Codex in `$S/cx2/art/lands.mjs`: nel gioco `shard` si chiama `time_shard`, perché `shard` esiste già).

## Da fare

1. **Codex**: `queue.log` dice a che punto è. Ordine: gli oggetti sono finiti; ora `eras.txt` (samurai, atlantis, neon, robot, mars, end), `scene.sh future` (scene giganti del futuro), avviate da `chain3.sh`. Guarda ogni foglio in `$S/cx2/sheets` prima di usare un modello, poi `strumenti/swap.sh <id>` e copia da `$S/nx/art`.
2. **E2 Samurai, E3 Atlantide**: come i Vichinghi. Il codice è già pronto in `$S/nxt` (Config, Trip, Visit, World, pacing: museo completo in circa 3 ore): mancano solo i modelli di Codex. Una voce in `Config.eras` (ordine per anni: grandpa 10-200, pirate 200-400, samurai 400-700, castle 700-1000, viking 1000-1500, pharaoh 1500-10000, atlantis 10000-20000, ice 20000-1e6, dino, lava, space), guadagni riscalati con `tests/pacing.luau`, `Config.reach.maxLevel` +10 ciascuna, `LOOKS` in Trip, `MONUMENTS` in World, `TALK` in Visit, `ERAS` in `art/build.mjs`. I salvataggi si adattano da soli (`Rules.repairReach`).
   Al loro arrivo: `ERAS` in `art/build.mjs` (+ `'samurai', 'atlantis'`), `worlds`/`friends2` aggiornati, foglio guardato, caricamento, `node art/build.mjs`, poi copiare `$S/nxt/{src,tests}` nel gioco e giro completo. Compagni nuovi (`friends2.mjs`, prova `scene_pals2.txt`): volpina `kitsune` ai samurai, cavalluccio `seahorse` ad Atlantide, `salamander` alla lava.
3. **E4 Il Futuro**: codice finito e provato, in `epoche/fut.patch` (comprende anche E2 ed E3; `epoche/nxt.patch` ha solo quelle due). Si applica dalla cartella del gioco con `patch -p1 < lavoro/epoche/fut.patch`; se nel frattempo il gioco è cambiato, rigenera la patch. Come funziona: `DESIGN.md` nella patch, sezione "Il Futuro".
   Mancano solo i modelli di Codex: epoche neon, robot, mars, end; `scene_pals2` (compagni), `scene_future` (scene giganti), `scene_gate` (Portale `ahead_*`, `grow_*`, `nook_*`, `icon_way`). Con gli oggetti provvisori passano: regole, ritmo, tipi, server, futuro, museo, isole, controller, schermate piene su telefono, tablet e PC. `meshes.test` resta rossa finché i modelli non ci sono: non pubblicare prima.
   `$S/fut/src/shared/Meshes.luau` contiene SOSTITUTI: non copiarlo mai nel gioco.
4. **Alla fine**, prima di rendere pubblico il gioco: questionario sui contenuti (risposte in DESIGN.md).

## Foto vere

Il simulatore disegna scatole al posto delle mesh. `strumenti/foto/`: `dump.luau` va in testa a una prova e stampa i pezzi (massimo 64 KB: filtra con `_G.near`, `_G.far`, `_G.least`), `photo.cjs` li fotografa con i modelli veri di `art/out`.

## Se la macchina è nuova

`$S` è la cartella temporanea della sessione: gli script qui dentro ne presuppongono il percorso, da adattare in `strumenti/env.sh`. Riparti con `scripts/setup.sh`, poi chiedi all'utente di rifare l'accesso a Codex dal telefono (`codex login --device-auth`). Codex lavora solo in una copia, senza rete.
