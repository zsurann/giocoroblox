# nucleo (ac11833fc157ebb8e)

Per ripartire: SendMessage a `ac11833fc157ebb8e`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

Your full assignment is in /tmp/claude-0/s/345570782772/scratchpad/core.txt (written by me, the orchestrator). Read it entirely and carry it out in /home/user/giocoroblox. Finish the whole of it, then report as it asks.

## Aggiunta

Style rule from the user for the rest of your assignment: smallest complete change. Reuse existing helpers, prefer deletion to addition, no options or layers nobody asked for, one small test per non-trivial rule. Never cut validation, save safety or anything RETE.md asks for. The scope is unchanged.

## Aggiunta

Follow-up task: the rewards core. Finish the net core first and leave it green, then do this in the same files (you own src/shared, src/server, tests/*.luau).
Read lavoro/PREMI.md (binding, with the API contract; keep those names, the UI agent builds on them now).
- Playtime gifts, 7-day streak with day-7 chest, free daily wheel, manual season claiming (with automatic delivery at month change), claim all for achievements, one Net.Gift remote (validated type/range/NaN, rate limited, server clock, server random).
- Reuse givePrize / Config.Prize; add a spin prize field only if needed. The streak replaces Rules.dailyGift's automatic grant: never less golden throws than today. The chest needs one exclusive trail that already exists as code/colours (no new asset); if no unused one exists, make it from existing particle/colour settings.
- Playtime counts only while the player's save is loaded; persist it with the save, day change in UTC while online included. Test accounts or repeated joins must not duplicate gifts. Seasons already in progress: tiers already delivered automatically stay counted as claimed, nothing is given twice or lost.
- No Robux path to wheel spins or chests, no new product or asset id. Expose the wheel and chest odds from Config so the client shows the real numbers.
- Tests: migration of old/corrupt saves, double claim, day boundaries, forgiven day vs reset, chest pity, wheel weights sum and distribution, season double claim, remote abuse (server sim test). Update tests/pacing.luau with these rewards for a player who claims everything: keep first-session pacing and rebirth times within the limits already asserted; tune the prizes, not the asserts.
Do this before your final report and include it there: final signatures, prize table with cash minutes per day, pacing before/after.

## Aggiunta

Contract change for the rewards core: the new save field is `save.presents`, NOT `save.gifts`. save.gifts already records delivered pass gifts (starter, vip): leave it untouched, otherwise they would be delivered twice. Same fields as in the contract; lavoro/PREMI.md is updated. Config.gifts keeps its name unless it already exists there. Add a test that an old save with gifts.starter/vip set keeps them and receives nothing twice.

## Aggiunta

For your information: a shop agent now owns src/server/Shop.luau, src/server/Owner.luau and the passes/products sections of Config.luau (owner gets everything free, gives passes, x2 FORCE pass, 9 Robux welcome item). It may make tiny exact edits in Rules/Net/init.server and will message you. Re-read those files before editing and do not revert its lines. x2 FORCE must be optional for pacing: free players' times stay as asserted. Nothing else changes in your task.

## Ultime cose dette (non verificate)

- Noted: smallest complete change, scope unchanged. Continuing with the server read.
- Net core first. While pacing runs, I'll update the headless tests and read the new spec.
- The separate field is cleaner, so I'm using `save.presents` and leaving `save.gifts` untouched.
- Pacing holds: crossing at 215 min and the whole journey at 710 min. I'll check the net core on the simulated server before adding the rewards.
- The net core is green on the simulated server: all 9 server files and the faults run pass. Next: rewards pacing and the remote abuse test.
- Those shop edits are compatible, so I'll keep them. While the measurement runs, I'll fix the gift test's startup and the formatting.
- The play gifts look too strong because the simulation never lets the x2 cash boost expire. That's a flaw in the simulation, not in the prizes, so I'll fix it there and measure again.
- No objection to those edits: I'm not rewriting those spots, and any further change of mine will be a small exact replacement. Next I'll check the landing step and the measurement.
- `repair` keeps pending fields, so the pending trade can carry the buried creature until it closes.
- That client test is outside the files I may edit, so I'll put it in the report. Now I'll check the results.

## Testo di core.txt

You own the CORE of a major mechanic change in a Roblox game (Luau --!strict, Rojo). Repo: /home/user/giocoroblox, game: giochi/throw-it-into-the-past. Read first: giochi/throw-it-into-the-past/lavoro/RETE.md (the approved design, binding), CLAUDE.md, .claude/skills/risparmio/SKILL.md. Navigate with `scripts/lean map [Module]`, rg and sed ranges; never open whole big files. Code comments are in Italian, brief, same style as the surrounding code; user-visible strings are English.

FILES YOU MAY EDIT: src/shared/{Config,Rules,Net}.luau, src/server/*.luau, tests/*.luau (Lune), tests/headless/server and faults when the rule they check has changed. Do NOT edit src/client (other agents do that next) — except nothing. Do not commit, push, publish, touch real DataStores, or call external services.

IMPLEMENT:
1. Config.eras in the new order (past: space,lava,dino,ice,atlantis,pharaoh,viking,castle,samurai,pirate,grandpa; then neon,robot,mars,end). income/force belong to the POSITION: positions 1-11 keep today's 11 values exactly, so the first 11 positions' economy is unchanged. from/to stay with each age, but since the flight goes forward in time, check every use of from/to/years (the journey within an age now runs from older `to` toward newer `from`; future counts up). Future ages continue the scale after position 11 with values you tune with tests/pacing. Config.pals must stay in era order (a test asserts it); per-era tables (powers, season, voyages posts, missions, unlocks, etc.) must be checked for position- vs id-dependence and handled deliberately.
2. One single axis: a throw goes as far as its force; beyond position Config.past it crosses the present and goes on into the future. Remove the past/future choice, the second-portal rule and the rebirth requirement (Rules.before/reached/aim/isAhead etc.). Simplify rather than adding layers. Remove dead code. If a function signature loses the `ahead` argument, list all client call sites for me.
3. Crossing: persistent server-side flag for "has crossed the present once", set by the first throw that crosses; expose one pure helper e.g. Rules.crossed(save) and one helper giving an age's display name or "???" for a given save. Players who already have future finds count as crossed.
4. Secret: the client must never receive what will be caught before the reveal beyond what the flight needs. save.next must not reach the client (find how State is sent; also anything derivable). Look at Net.Throw: it currently carries everything up front to the client at release; keep the server authoritative; keep the payload if the client needs it for the show, but note it. If Rules on the client uses save.next anywhere, list the sites.
5. Save migration, once only, idempotent, versioned, in Rules.repair (or where existing migrations live): rename past era ids by position (old position k -> new age at position k: grandpa->space, pirate->lava, samurai->dino, castle->ice, viking->atlantis, pharaoh->pharaoh, atlantis->viking, ice->castle, dino->samurai, lava->pirate, space->grandpa) in EVERY place where a save stores an era id or index or a find key: finds, pen, versions book, voyages, capsule, star, pending trades and the trade ledger, best throw, achievements, season, brakes, codes... Enumerate them by reading the Save type. A migrated save must have identical Rules.income and identical pen. Handle pending trades/ledger entries that straddle the update safely (no duplication, no loss). New saves start on the new version. Reference other persistent stores using era ids (leaderboards, board of rare finds) too.
6. Update Lune tests for the changed rules (never weaken a check merely to get green; change an assertion only where the design changes the rule, and say which and why) and add tests: order of eras, single axis crossing, ??? gating, migration (income equal, idempotent, trades, voyages), secret not sent. tests/pacing must hold with the existing targets for the first session and the 12 hours; the "Portale del Futuro" assertion becomes the time to first crossing: choose a target consistent with a ~12 h whole journey and justify it. tests/pacing takes ~40 s.

VERIFY: export PATH=/home/user/giocoroblox/.tools/bin:$PATH, from the game folder: stylua --config-path ../../stylua.toml src tests; lune run each tests/*.luau (tests/lingue may fail for new phrases: leave it, tell me the phrases); luau-lsp analyze --definitions=@roblox=../../.tools/globalTypes.d.luau --sourcemap=sourcemap.json --base-luaurc=../../.luaurc src (remaining errors allowed only in src/client, list them). Four headless simulations are using the CPU in the background from a separate copy: do not kill them.

REPORT (max 90 lines): final eras table (id, income, force); final public API with exact signatures for the client agents; fields of Net.Throw and how the client should compute the path of eras for a throw (including the crossing); every client call site that must change, as file:line + what; test changes with reasons; median pacing numbers; anything uncertain or not verified, honestly.