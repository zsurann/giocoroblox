---
name: delega
description: Come si lavora a Throw It Into The Past, sempre. Il modello principale fa il capo, gli agenti economici fanno il lavoro, il capo controlla, corregge e pubblica. Usala all'inizio di ogni richiesta dell'utente che comporta un lavoro.
---

# Delega permanente

L'utente lo vuole sempre, senza chiederlo ogni volta: ogni lavoro va ad agenti meno costosi; il modello più potente analizza, corregge, migliora e pubblica.

| Lavoro | Agente | Modello |
|---|---|---|
| Cercare, capire, leggere log e codice | `cercatore` | haiku |
| Codice, interfaccia, testi, Blender | `operaio` | sonnet |
| Lanciare prove e leggerne l'esito | `collaudatore` | haiku |
| Decidere, rivedere, unire, pubblicare | il capo | principale |

Eccezione: una modifica di poche righe già individuata, o una risposta. Spiegarla a un agente costa più che farla.

## Il giro

1. **Capire.** Leggi `lavoro/RIPRESA.md` e i ricordi. Se serve cercare, `cercatore`.
2. **Dividere.** Parti indipendenti insieme, al massimo 4 agenti. Due agenti mai sugli stessi file: a ciascuno la sua copia, `git worktree add --detach /home/user/wt-<nome>`.
3. **Incarico**, breve e completo: obiettivo, cartella, file da cui partire, cosa non toccare, prove da fare, cosa consegnare. L'agente non vede la conversazione.
   Prove dell'agente: Lune, tipi e formato, più la sola simulazione che riguarda la sua modifica. Tutte le altre le fa il capo su GitHub dopo l'unione: quattro agenti che simulano insieme qui si rallentano a vicenda.
4. **Controllare.** `git diff` della copia, la foto o il foglio di ogni cosa che si vede, l'esito delle prove. Il rapporto dell'agente non basta mai. Difetto piccolo: lo correggi tu. Difetto grande: `SendMessage` allo stesso agente, che ricorda già tutto.
5. **Salvare subito.** Commit della copia e unione nel ramo di lavoro, poi push. Un lavoro solo locale è un lavoro che un'altra sessione non vede: il 30/12/2026 Codex ha pubblicato la beta con l'interfaccia vecchia per questo.
6. **Pubblicare** solo con le prove verdi, nell'ordine di RIPRESA.md, e controllare con `scripts/lean beta`.
7. **Annotare** in RIPRESA.md: fatto, manca, dove sta.

## Quando finisce il limite d'uso

Gli agenti fermati riprendono con `SendMessage` allo stesso id. Prima: commit, push, RIPRESA.md, e un promemoria all'ora del ripristino.

## Accorciare i processi

La seconda volta che un procedimento si ripete diventa uno script o una skill, nella stessa consegna. Ci sono già:

- `scripts/lean map | doc | check [prove] | beta`: orientarsi, provare, verificare la pubblicazione.
- `scripts/lean prove` (dopo il push, in sottofondo): tutte le prove su 12 macchine di GitHub, stampa solo i rossi o VERDE. È il giro da fare prima di unire in `main`; in locale solo la prova che si sta correggendo. Consuma i minuti mensili di GitHub: un giro per consegna, non per ogni modifica. Tempi per dividere i turni in `tests/headless/tempi.txt`.
- `scripts/setup.sh`: compila il simulatore corretto, circa un terzo più veloce.
- skill `roblox-cinematic-director`: ogni animazione importante; va citata nell'incarico.
- skill `pet-blender`: un pet nuovo da un file solo, con foglio e animazioni.
- `art/pets-build.py`: dai modelli al gioco. `lavoro/strumenti/up.sh`: carica un modello.
- `python3 lingue/traduci.py`: le frasi nuove in 45 lingue. `python3 scripts/prodotti.py`: il catalogo.
