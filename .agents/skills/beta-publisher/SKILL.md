---
name: beta-publisher
description: Verifica pubblicazione Roblox da GitHub Actions.
---

Dopo il push su main esegui scripts/lean beta con SHA completo. Se in corso attendi il run esistente. Su errore leggi solo lo step fallito, oscura segreti. Conferma versione solo con isPublished=True. Non avviare un secondo deploy.
