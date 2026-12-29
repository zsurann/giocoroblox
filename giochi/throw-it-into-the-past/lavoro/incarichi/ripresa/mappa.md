# mappa (a7c6d054b1024387d)

Per ripartire: SendMessage a `a7c6d054b1024387d`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

Roblox game (Luau --!strict, Rojo; not web or React Native). Repo /home/user/giocoroblox, game giochi/throw-it-into-the-past. Owner's request: "research how the best roblox games make their maps feel alive, study environmental animations, ambient sounds, particle effects and small details that react to players, then apply those same techniques to my games without hurting the performance". The research summary and the binding design with hard performance budgets are in lavoro/VIVO.md: read it first, then CLAUDE.md, .claude/skills/risparmio/SKILL.md (cheap navigation), and the skills roblox-animation-vfx, roblox-audio, roblox-performance in .claude/skills/. If useful complete the study with https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/develop-a-moving-world.md, /docs/environment/global-wind.md, /docs/performance-optimization/improve.md.

OWNERSHIP: you own ONE new module src/client/Ambient.luau (split only if it really gets too large), one line to start it in init.client.luau (small exact Edit; re-read right before), src/client/{Alive,Pen,Stalls}.luau only for the minimal hooks you need, new sound sources in lavoro/suoni/, and tests/headless/client/ambient.test.luau. Five other agents are editing at once: core (src/shared, src/server; World.luau builds the plaza), UI (Hud, Ui, windows, Stalls is a UI window too: ask before touching it), flight (Aim, Trip, Cinematic, Moments, Effects, Web), capture (Births, Reveals), shop (Shop, Owner). Read their files, never edit them. If you need a tag, attribute or position from server World.luau prefer finding what already exists (trees, flags, lanterns, fountains, tower bells, grass, flowers, stalls); do not add server parts for decoration: build small client-side props where needed. For the throw gust use an existing event/attribute that already tells clients that someone throws.

BUILD everything in VIVO.md sections 1-7. First inventory what the plaza and the walkable eras (Visit/Lands) already have and animate that; reuse Alive's distance selection, light/touch detection and BulkMoveTo flush rather than a second system. Existing models and look unchanged, saturated colours, no gears, no strong flashes or white glare. No third-party modules. React also to other players nearby, not only the local one. Handle streaming, respawn, leaving/entering an era, light graphics switched on at runtime (everything must be released), and cleanup.
SOUNDS: check src/client/Sound.luau for what exists. Synthesize the missing ambience loops and short one-shots with the Python tools in lavoro/suoni (original, seamless loops, mono, small files, gentle volume, C major where tonal), save them where the other sources live, and in Sound.luau leave the id empty/0 for the new ones so that they are silently skipped until uploaded: uploading is the orchestrator's step, do not upload. List names, seconds and files in the report.

PERFORMANCE IS A REQUIREMENT, not a wish: measure in the test the average cost of your update with os.clock over many frames with 6 players around, on PC, touch and light settings; count moved parts, live particles, sounds and instances; assert the budgets of VIVO.md; assert zero work when far or light, and no growth after 5 minutes simulated and after repeated enter/leave. State clearly that simulator timing is not device timing.

VERIFY: export PATH=/home/user/giocoroblox/.tools/bin:$PATH; stylua, luau-lsp as in scripts/check.sh; own copy under /tmp/claude-0/s/345570782772/scratchpad/vivocopy; at most ONE simulation at a time (CPU shared by 6 agents; do not kill other processes; take momentarily broken files from git HEAD in the copy). Smallest complete change, short Italian comments only for the why. No commit, push, publish or upload.

REPORT max 40 lines: what now moves/reacts/sounds, measured costs and counts per setting, tests with results, sounds to upload, what must be checked in Studio or on a phone, open points.

## Aggiunta

Colour rule for the living map: read lavoro/COLORE.md (short, binding). Your ambient life is scenery: green, blue, violet, one step below the protagonist; warm gold/orange only for what invites the player (leaves drawn into the portal may turn golden near it). No bright or moving detail that competes with THROW!, the portal or a ready reward. A colour pass on the static map (World, lighting) follows later by another agent; do not do it.

## Ultime cose dette (non verificate)

- Those are mine: I ran `pip download scipy` in that folder, and the download wasn't needed. I'll check the files and delete just those two.
- The wheels are gone. While the simulation runs, I'll fix the last type error in the source.
