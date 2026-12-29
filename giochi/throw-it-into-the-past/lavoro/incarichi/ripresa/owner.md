# owner (a739c5982ccc97993)

Per ripartire: SendMessage a `a739c5982ccc97993`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

Roblox game (Luau --!strict, Rojo), repo /home/user/giocoroblox, game giochi/throw-it-into-the-past. The owner sent a video of another game's admin panel: "voglio l'owner panel esattamente così". Build it completely, client and server.

READ FIRST: lavoro/OWNER.md (binding spec from the video), then look at the frames in /tmp/claude-0/s/345570782772/scratchpad/ownerref/ : sheet.png (whole video), f1.6, f8.6, f10.2, f11.2 and f17.2 (BUFFS cards and running state), f20/f22/f23.5 (beam in the plaza), f12.6, f15. Match layout, proportions, colours and behaviour; use our own icons (src/client/Icons.luau, icon_* only, no gears) and our game's names. Then CLAUDE.md, .claude/skills/risparmio/SKILL.md, roblox-security, roblox-ui, roblox-networking and roblox-data-stores skills, lavoro/UI.md and COLORE.md (the panel follows OWNER.md where they differ).

OWNERSHIP: you own src/client/OwnerPanel.luau and, for everything except the pass-giving part, src/server/Owner.luau; new server module(s) such as src/server/Buffs.luau; a new client module for the plaza beam/small HUD icon; tests/headless/server/owner.test.luau and a new client test. Other agents work at the same time in this tree: shop a5f1ea98781f4356f is finishing the GIVE PASS server action inside Owner.luau (agree with it via SendMessage, do not touch its lines, show it in PLAYERS); core ac11833fc157ebb8e owns src/shared, init.server, World; UI a449597c622111ef4 owns Hud, Ui and other windows (it will no longer touch OwnerPanel; ask it for one place for the small buff icon and for a FEEDBACK entry in SETTINGS); living map a7c6d054b1024387d owns Ambient. In their files only tiny exact edits, re-read immediately before, and tell them. Never reformat.

IMPLEMENTATION NOTES
- Reuse what exists: owner actions, event system, announce/restart banners, server luck, codes, purchase receipts, Analytics, Board's MessagingService pattern, Trip/Effects show effects. Look before you build. Keep every current owner function reachable.
- Buffs: one server module with active buffs {kind, factor, ends, by, all}; multipliers enter through the existing server-side formulas in one place each (cash, Force, luck, mark, size), pure math in Rules with Lune tests. They never write to saves other than through normal earnings. Replacing a running buff of the same kind, STOP and STOP ALL work locally and globally; late servers read MemoryStore; duplicate or late messages are idempotent (id + end time). Displayed odds stay truthful during buffs. Interaction with the paid server luck and paid boosts: purchased time is never lost or shortened.
- Admins, feedback, codes switches and revenue totals need persistence: use the project's existing store patterns with pcall, retries, UpdateAsync, capped sizes and graceful "not available"; new store names only, never touch the players' save store. No writing to real stores from here: everything runs in the simulator.
- FEEDBACK stores only filtered text, a userId and time, capped, one message per player per 10 minutes. LOOKUP reads a profile without loading/locking it. REVENUE counts real receipts only and excludes free owner deliveries.
- Role checks in one function used by every action with an explicit allow-list for ADMIN; default deny; validated types, ranges, NaN, length; rate limits; every action logged.
- Client: build with shared pieces of Ui.luau where they fit; the whole panel reachable by pad, B closes, usable at 844x390 with >= 44 px targets (the left column scrolls), 1024x768, 1280x720, console safe areas. The on-screen centre stays free outside the panel.
- Smallest complete code for all 14 tabs; short Italian comments only for the why; English UI text; list the new phrases in the report (do not edit lingue/). The panel is only for the owner and admins, so it needs no translation, but the banners players see do.

VERIFY: export PATH=/home/user/giocoroblox/.tools/bin:$PATH; stylua, luau-lsp as in scripts/check.sh; Lune tests; own copy under /tmp/claude-0/s/345570782772/scratchpad/ownercopy, at most ONE simulation at a time (CPU is shared by 8 agents, never kill other processes; take momentarily broken files from git HEAD in the copy). Tests: a normal player and an admin sending each owner action; buff start/stop/expiry/replace; global message received twice; late server; odds shown under a buff; STOP ALL. Take 2D screenshots of MESSAGES, BUFFS (one running) and PLAYERS on phone and PC, compare them with the frames and iterate until they really look alike (the simulator's font and images are imperfect: judge layout and colours). No commit, push, publish or upload.

REPORT max 45 lines: what each tab does, remote/action list with roles, tests with results, screenshot paths, new phrases, what must be checked in real Roblox (MessagingService, MemoryStore), open points.

## Ultime cose dette (non verificate)

