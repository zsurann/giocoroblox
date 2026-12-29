# Anti slop: il gioco deve sembrare di una mano sola

Niente bugie: mai "fatto a mano", autori o recensioni inventati; avvisi e dichiarazioni dovute restano.
Colori saturi: scelta voluta. Ogni colore, icona e testo ha un motivo.

## Voce
Un viaggiatore nel tempo pasticcione: frasi brevi, concrete, un po' buffe, capibili a 9 anni.
Si dice **pet** (mai creature/relic), **net** (mai bag), **force** (mai sand, salvo l'evento SAND RUSH). I tasti nominati si scrivono come sul tasto.
Prezzi, probabilità, acquisti e regole Roblox: chiari e seri, senza battute.

## Prima di pubblicare
- **Testi**: `python3 scripts/antislop.py` verde (è in `check.sh`); frase nuova letta a voce alta; traduzioni rifatte.
- **Icone**: solo quelle del gioco, stesso contorno e stessa luce; niente emoji di sistema; niente ingranaggi (clessidre).
- **UI**: centro libero; una cosa risalta per finestra; massimo 3 righe di testo in una scheda; numeri sempre con `format`.
- **Modelli**: pet della stessa famiglia (occhi, proporzioni, materiali); il più raro è più grande; guardati da vicino nel motore vero.
- **Animazioni**: anticipo, colpo, assestamento; un effetto protagonista alla volta; il pet si vede sempre; niente bagliore che copre.
- **Suoni**: ascoltati uno per uno, stesso volume, variazione di tono sui ripetuti; niente bip nudi.
- **Vetrina**: mostra quello che si gioca davvero (lancio della rete, pet veri); foto del gioco; stesse parole del gioco; niente scritte storte o particolari senza senso.

## Difetti aperti (in ordine di peso, 29/12/2026)
1. Vetrina di un altro gioco: lancio di corona e spada, "HATCH CREATURES" (`lavoro/vetrina/pagina-1`, `-3`, `-4`, `icona-1`). Rifare con la rete e "CATCH PETS FROM EVERY AGE!".
2. Emoji di sistema accanto alle icone disegnate: `World.luau:888`, `Boards.luau:214`, `Crowd.luau:92`, `Paradox.luau:39`, `Shop.luau:260`, `init.server.luau:395`, barra della fortuna. Usare `Ui.sticker`.
3. Ingranaggio su Settings, vietato: `Icons.luau:56`, `Hud.luau:399`, `Profile.luau:382`. Nuova icona (clessidra o cursori).
4. Finale raro: raggi, quadrati neon e testi coprono il pet (foto `odds-1280-9-return`). Un solo fondo a raggi nel colore della rarità, pet grande al centro, via i quadrati.
5. Stessa cosa, due nomi (resto): tasto PETS e finestra/avvisi "PEN"; "find/treasure/pet"; pass "creature per throw"; "hourglass sand" nel VIP; `CANVAS BAG`... per la rete (`Config.luau:1103`, non mostrati oggi: toglierli o chiamarli NET).
6. Eroi del pass: tre immagini con la stessa posa di cornice, corona a tutti e brillantini ovunque. Uno sfondo per stagione, corona solo al reale.
7. Suoni tutti sintetizzati da script (`Sound.luau:2`, `lavoro/suoni/effects.py`), mai verificati a orecchio. Ascoltare; dove suonano da bip usare i CC0 di `lavoro/suoni/SFXMINT.md`.
8. Scheda VIP: muro di sei righe piccole (`ShopPanel.luau`, foto `icone-ShopPanel`). Tre vantaggi con icona, il resto dietro "i".
9. Gergo da sviluppatore: "A click off time is worth half; quick repeats have none." (`lingue/testi.luau`, testo di probabilità: riscrivere col sì dell'utente), "Saving progress • Automatic transfer" (`UpdateBanner.luau:36`).
10. "JACKPOT!", "ALL GREEN", "All JACKPOT clicks": due nomi per lo stesso colpo (testi di probabilità, `lingue/testi.luau`).
