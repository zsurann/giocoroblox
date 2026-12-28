# Strumenti Codex del progetto

Dalla radice su Linux x64 con Node 24.15+, npm, Python 3 e curl, eseguire
`scripts/compact/install.sh` e `scripts/compact/verify.sh`. Le versioni sono
fissate da npm ci e SHA-256. I moduli sono in .tools/compact. Ripetere
l'installazione in un clone nuovo. Nessun hook globale o modifica al modello.

| Comando | Uso |
|---|---|
| `scripts/lean graph query -l 4 Icons.draw` | Aggiorna l'indice locale del gioco, cerca simboli |
| `scripts/lean git log -10` | Riassume i commit tramite RTK |
| `scripts/lean check` | Esegue scripts/check.sh, restituisce lo stesso codice e indica il log completo |
| `scripts/lean summary FILE EXIT` | Riassume un log esistente senza rieseguire la build |
| `scripts/lean beta` | Usa gh autenticato per verificare la versione associata a HEAD su main |
| `scripts/lean gain` | Stima aggregata delle sole operazioni RTK del progetto |
| `scripts/lean tokens < FILE` | Conteggio indicativo o200k_base, per input testuali di dimensioni contenute |
| `scripts/lean usage` | ccusage offline sui log CLI disponibili all'utente, anche di altri progetti |
| `scripts/compact/context-cli` | Avvia la CLI dalla radice con Context Mode per la sola sessione |

Per il controllo servono le dipendenze documentate in CLAUDE.md e accesso
al registro Wally. Un test saltato è indicato nel riepilogo. La directory
.tools può contenere log privati e statistiche. Non condividere la cache.
Il database .codegraph resta nella cartella del gioco fuori dai percorsi
Rojo. Le ricerche possono omettere collegamenti dinamici. Controllare le
modifiche su diff e sorgenti integrali prima del commit.
