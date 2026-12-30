# Giochi Roblox

Rispondi in italiano, breve, codice completo. Ruolo: sviluppatore e designer Roblox professionista.

Regola permanente dell'utente: per ogni richiesta usa in autonomia skill, plugin, dipendenze e strumenti installati, ogni volta che servono, senza aspettare che li nomini.

Regola permanente dell'utente: ogni lavoro si delega ad agenti più economici (`.claude/agents`: cercatore, operaio, collaudatore) e il modello principale controlla, corregge, migliora e pubblica. Carica la skill `delega` a inizio richiesta.

Meno token: a inizio compito carica la skill `risparmio`. Orientati con `scripts/lean map [Modulo]` e `scripts/lean doc [titolo]`, non aprendo file interi.

## Struttura

- `giochi/<nome>/`: un progetto Rojo per gioco, con `default.project.json`, `src/{shared,server,client}`, `tests/*.luau` (Lune, logica pura), `tests/headless/{server,client}/*.test.luau` (partita simulata con 2 giocatori: solo server, oppure con interfaccia e foto in `build/screenshots`; `faults` per i guasti simulati, dove gli avvisi sono ammessi) e `wally.toml` se servono pacchetti.
- `.claude/skills/roblox-*`: carica le skill che riguardano il compito prima di scrivere codice.
- `.claude/licenses/`: fonti e licenze delle skill.

## Comandi

- `scripts/setup.sh`: installa la toolchain in `.tools/`. Eseguilo a inizio sessione se `.tools/` manca. Sul PC: `rokit install`.
- `scripts/check.sh giochi/<nome>`: formato, lint, tipi, test, build, partita simulata con 2 giocatori. Deve passare prima di ogni commit: `scripts/lean check` fa lo stesso per Throw It Into The Past e stampa solo il riassunto.
- `scripts/lean prove`: dopo il push, tutte le prove divise su 12 macchine di GitHub. Verde prima di unire in `main`. Sistema di prove sempre il più veloce possibile, di iniziativa (regola dell'utente).
- `scripts/lean beta`: esito della pubblicazione. Ogni push su `main` pubblica la beta con la CI, che salta le simulazioni.
- `tests/engine/run.sh throws|interface|walk|visit|meshes|scenes` (dalla cartella del gioco, dopo aver pubblicato): stesse cose nel motore vero di Roblox, senza grafica né fisica e senza toccare i salvataggi.
- Formattare: `.tools/bin/stylua giochi/<nome>`.
- Lint: `selene` gira dentro `scripts/check.sh` (`selene.toml` e `roblox.yml` del gioco). Un gioco nuovo parte dalla skill `nuovo-gioco`.

## Regole di codice

- `--!strict` ovunque (già attivo in `.luaurc`). Verifica le API incerte su `https://create.roblox.com/docs/<pagina>.md`.
- Il server decide tutto: valute, danni, premi, acquisti. Il client manda intenzioni, mai quantità o prezzi. Valida e limita ogni remote.
- Salvataggi con ProfileStore. `ProcessReceipt` idempotente.
- La logica pura (economia, progressione, probabilità) sta in ModuleScript senza servizi Roblox, così Lune la testa.
- Con Rojo la fonte è il file su disco: non modificare in Studio gli script sincronizzati.

## Regole di design

- Prima del codice, una pagina: fantasia del giocatore, ciclo di 30 secondi, obiettivo di sessione, motivo per tornare domani, motivo per invitare amici.
- Il divertimento parte entro 60 secondi: il rimbalzo alla prima partita pesa sulle raccomandazioni di Roblox (`roblox-growth`).
- PC, tablet, telefono e console sempre alla pari: UI in Scale, pulsanti grandi, aree sicure (anche dei televisori), tocco, tastiera e controller (ogni tasto raggiungibile con le frecce, B chiude), fluidità. Ogni interfaccia si prova su tutti e quattro.
- Ogni animazione importante (cattura e scoperta del pet, viaggio nel tempo del lancio, nascite, forzieri, rinascita) si progetta con la skill `roblox-cinematic-director`: deve essere straordinaria, e più è raro più è grande.
- Ogni azione ha una risposta visiva e sonora. Numeri dell'economia calcolati con `roblox-simulator-economy`.
- Pubblico giovane: probabilità degli oggetti casuali mostrate, niente pressione all'acquisto, regole Roblox rispettate.

## Limiti nel cloud

Roblox Studio non gira qui. `rbx-headless` è un simulatore: non verifica fisica reale, grafica, input touch, fluidità o replicazione completa: dillo, e prova in Studio dal PC tramite il suo server MCP.
Regola permanente dell'utente: finita una modifica, pubblicala sempre su Roblox e fai sempre il merge su GitHub, senza chiedere.
Caricare asset, toccare DataStore reali o creare prodotti richiede invece il sì esplicito dell'utente ogni volta.

## Compattazione

Nel riassunto tieni: richiesta dell'utente, file toccati e perché, prove fatte con l'esito, cosa manca. Togli uscite dei comandi, elenchi di file e codice già salvato.
