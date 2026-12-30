---
name: nuovo-gioco
description: Creare un gioco Roblox nuovo in questa repo, da zero, con il progetto di partenza, la rete tipizzata (Blink) e l'interfaccia (Fusion) già scelti. Usala quando l'utente chiede un altro gioco, non per Throw It Into The Past.
---

# Nuovo gioco

1. Prima la pagina di design (CLAUDE.md, "Regole di design").
2. Scheletro: `github.com/frrazer/roblox-game-boilerplate`, commit `74ba12b`, licenza Unlicense. Scaricalo nello scratchpad, copia in `giochi/<nome>/` solo `src`, `default.project.json`, `wally.toml`. Restano nostri: `.luaurc`, `stylua.toml`, `scripts/check.sh`, le regole di CLAUDE.md. I suoi AGENTS.md e script PowerShell non servono.
3. Salvataggi: `lm-loleris/profilestore@1.0.3` tra le `server-dependencies`, usato come in Throw It Into The Past.
4. Rete: Blink. Si scrive `net.blink`, il comando `blink net.blink` crea i moduli nei percorsi scritti in testa al file (`option ServerOutput = "./src/server/net"`, `option ClientOutput = "./src/client/net"`). Il tipo è controllato da Blink; permessi, distanza, frequenza e prezzi li controlla sempre il server a mano. Sul PC arriva con `rokit install`; nel cloud i binari non si scaricano: `git clone --depth 1 --branch v0.18.9 https://github.com/1Axen/blink` nello scratchpad, poi `lune run <cartella>/src/CLI/init.luau net.blink`.
5. Interfaccia: Fusion, `elttob/fusion@0.3.0` tra le `dependencies`.
6. Lint: copia `selene.toml` e `roblox.yml` da Throw It Into The Past.

Throw It Into The Past non passa a Blink e Fusion: rete e interfaccia sue sono finite e provate, riscriverle porta solo rischi.
