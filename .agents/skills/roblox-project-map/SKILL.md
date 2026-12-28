---
name: roblox-project-map
description: Localizza moduli e dipendenze Luau.
---

Usa scripts/lean graph query -l 5 SIMBOLO, poi graph callers o graph impact. Ogni ricerca sincronizza il grafo locale. Parti da src/server/init.server.luau per il server, shared/Rules e EconomyMath per progressione, client/Aim e Icons per UI. Verifica riferimenti dinamici con rg.
