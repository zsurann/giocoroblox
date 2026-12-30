# Throw It Into the Past
Rispondi in italiano. Progetto Rojo in giochi/throw-it-into-the-past. Per il gameplay consulta CLAUDE.md e la skill Roblox pertinente in .claude/skills.
Pet solo nel recinto, mai al seguito. UI: quella di lavoro/UI2.md (cinque immagini di riferimento dell'utente), non rifarla. Pet: i 15 fatti in Blender con la skill .claude/skills/pet-blender (art/pets), approvati dall'utente; quelli Vesper e pal_* sono solo la riserva. Prima di pubblicare leggi lavoro/RIPRESA.md. Beta privata. Per nuovi asset, DataStore reali o prodotti serve consenso esplicito.
Usa scripts/lean per ricerche, log e verifica beta. Se manca .tools/compact/node_modules, scripts/compact/install.sh su Linux x64 con Node 24.15+. Senza dipendenze usa rg mirato e scripts/check.sh. Non omettere verifiche o dettagli decisivi per risparmiare token.
Prima del commit esegui scripts/lean check. Su main la CI pubblica la beta. Controlla scripts/lean beta e segnala eventuali test saltati.

Per lavori delegabili, affida la maggior parte dell'implementazione a subagenti gpt-6-luna con reasoning low e fork none, contenendo costo e contesto. Niente delega ricorsiva. Il coordinatore rivede tutte le modifiche, esegue la verifica finale e pubblica il lavoro su un ramo GitHub separato da main; non fare merge né avviare la beta. Rispetta sempre i consensi e i vincoli del progetto.
