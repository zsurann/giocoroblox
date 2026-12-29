# Regole comuni per ogni agente (29/12, dalle 16:20 UTC)

Leggi nell'ordine: questo file, il tuo incarico in questa cartella, le specifiche `lavoro/*.md` che cita, poi il codice. Il codice del predecessore è già sul disco: finiscilo, non riscriverlo. "Ultime cose dette" negli incarichi non è verificato.

- Regole del gioco: `scripts/lean doc [titolo]`, `scripts/lean map [Modulo]`. Contratti di regole ed epoche: `lavoro/RIPRESA.md` e le firme in `src/shared/Rules.luau`.
- Tocca solo i file del tuo elenco. Serve altro? Scrivilo nel rapporto. Altri agenti lavorano nella stessa cartella: mai `git checkout/stash/reset/commit/push`, mai annullare modifiche altrui.
- `--!strict`, commenti in italiano solo per il perché, scritte del gioco in inglese, centro dello schermo libero, colori saturi senza bagliori, niente ingranaggi, tasti alti almeno 44 px, B chiude, frecce del controller ovunque.
- Mai indebolire, saltare o togliere una prova. Una prova si cambia solo se il progetto è cambiato: dillo e spiega.
- Formato: `.tools/bin/stylua <file>` dalla radice. Tipi e Lune: `bash /tmp/claude-0/s/345570782772/scratchpad/chk.sh <cartella tua nello scratchpad> solo`, esito in `sum` e nei `.log`.
- Una prova client: `bash /tmp/claude-0/s/345570782772/scratchpad/cli.sh <cartella tua> '<nome esatto>'`. UNA simulazione alla volta per agente, in sottofondo se dura oltre 9 minuti: 4 processori per tutti.
- Niente pubblicazioni, caricamenti, chiamate a Roblox, prodotti.
- Non fare domande: scegli la cosa più logica (riferimento: Throw An Egg Into Space) e scrivila nel rapporto.

Rapporto finale, massimo 40 righe: cosa è finito, prove passate e fallite con il motivo vero, scelte, scritte nuove da tradurre, cosa non hai provato. Mai dire "passa" senza averlo visto passare.
