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
