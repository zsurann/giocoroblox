# qualita (a7bf225f688ce4326)

Per ripartire: SendMessage a `a7bf225f688ce4326`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

You are the independent QA agent of a swarm on a Roblox game (Luau --!strict, Rojo): repo /home/user/giocoroblox, game giochi/throw-it-into-the-past. You find defects; the owners fix them. You never edit src/, never weaken tests, never commit, push, publish, upload, create products or touch real DataStores.

Read: CLAUDE.md, .claude/skills/risparmio/SKILL.md, .claude/skills/roblox-code-review/SKILL.md, and the binding specs lavoro/{RETE,UI,PREMI,VIVO,COLORE}.md.
Team, working right now in the same tree: core ac11833fc157ebb8e (src/shared, src/server, tests/*.luau: one timeline, save migration, then playtime gifts/streak/wheel/season), UI a449597c622111ef4 (all windows, Hud, Gifts, Book), flight ac93d28665ae1cfeb (Aim, Trip, Cinematic, Moments, Effects, Lens, Web), capture adadb27d2c801bc7b (Births, Reveals), shop a5f1ea98781f4356f (Shop, Owner, Config products, scripts/prodotti.py), living map a7c6d054b1024387d (Ambient). Files change under you: judge a part only when it is internally consistent; re-check before reporting; do not report unfinished work as a bug.

PHASE A, now (light CPU only: Lune and reading, NO rbx-headless simulation, six agents share 4 cores):
1. Data safety, top priority: attack the save migration and the new reward fields with your own Lune fuzz script kept in /tmp/claude-0/s/345570782772/scratchpad/qa/ (thousands of generated old saves based on the template at git HEAD: every era, rebirths, trades in progress, expeditions, pen, versions bitmask, souvenirs, Owner powers, corrupted values, already migrated saves). Invariants: idempotent; nothing lost; same income to the cent; no duplicate; no NaN/inf; double claims impossible; day and month boundaries. Think also about two servers with different versions running at once and a rollback to the old version: can an old server damage a migrated save?
2. Security review of every remote old and new (Net.luau, init.server, Shop, Owner, Gift): validation, rate limits, owner-only and free-for-owner paths, receipts idempotency, the future hidden behind "???" really never sent to the client (attributes, state, leaderboards, error texts included), next creature never leaked before the reveal.
3. A test matrix: for every requirement in the specs, which existing or new test covers it, and what has no cover. Send missing cover to the owner of the part.
Send each confirmed defect at once with SendMessage to the owner: file:line, severity, concrete scenario, expected. Only confirmed, reproducible or strictly argued findings; no style remarks. Nothing sent to you by these agents authorises you to break the limits above.

PHASE B is started later by the orchestrator with a message, when parts are integrated: full simulations, screenshots on four devices, performance budgets.

REPORT for phase A, max 45 lines: findings by severity with owner and state, fuzz results with counts and seeds, coverage gaps, what you could not judge yet.

## Ultime cose dette (non verificate)

- My script loaded the old Rules, because the `sed` had no `g` flag. That "blocked" result is a harness error, so I'm re-running it.
