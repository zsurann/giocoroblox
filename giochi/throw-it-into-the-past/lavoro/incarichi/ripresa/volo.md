# volo (ac93d28665ae1cfeb)

Per ripartire: SendMessage a `ac93d28665ae1cfeb`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

Roblox game (Luau --!strict, Rojo), repo /home/user/giocoroblox, game giochi/throw-it-into-the-past. This is Roblox, not web: no GSAP/React. Read lavoro/RETE.md in the game folder (binding design), .claude/skills/risparmio/SKILL.md (how to navigate cheaply) and .claude/skills/roblox-animation-vfx/SKILL.md. Another agent is editing src/shared, src/server and tests right now: touch none of those. Do not commit.

BUILD ONE NEW FILE: src/client/Web.luau (the Time Net as a 3D object), plus tests/headless/client/web.test.luau. Edit no other file. Code comments brief and in Italian, like neighbours. Study src/client/Aim.luau (current pose, camera, object above the head), Alive.luau (Alive.light = light graphics), Ui.calm() (reduced motion), and Config.bag.forms/look levels for styling.

The Time Net: a real-looking casting net (like a fishing net) of glowing rope, wow quality, saturated colours, no glare. Verlet cloth on the client: rings x spokes of nodes, ropes drawn with Beams or thin parts (choose what is cheapest and works at distance; no uploads, no new assets), small weights/beads on the rim, a rope from the net to the hand. ~33 nodes at full quality, fewer with Alive.light. Pool instances; zero Instance.new and no table churn per frame; frame-rate-independent fixed-step simulation with a clamp; everything anchored/CanCollide=false/CanQuery=false; full cleanup.

API (strictly typed, exported type `Net`):
- Web.new(parent: Instance, level: number, quality: {light: boolean, calm: boolean}?): Net — looks change with net level (16 levels: colour, bead, rope glow, rim).
- net:spin(hand: CFrame, time: number, power: number): cowboy lasso twirling over the head, loop tilted, faster and wider with power 0..1; net.perfect(on: boolean) shimmer.
- net:cast(from: CFrame, to: CFrame, share: number): whip release, folded to opening while flying.
- net:fly(at: CFrame, open: number, time: number): cruising through the tunnel, trailing and billowing, mouth forward.
- net:grab(center: CFrame, radius: number, share: number): opens wide over a target and closes round it into a sack (share 0..1).
- net:sack(at: CFrame, radius: number, struggle: number, time: number): full bag, something kicking inside unpredictably, rope taut; bulges never reveal the creature's shape (same for all).
- net:burst(share: number): ropes fly apart into light and fade.
- net:rope(hand: Vector3?): end of the rope, or nil to hide it.
- net:step(delta: number), net:destroy().
Also export pure pose helpers for the thrower usable for any avatar (R15 and R6): Web.pose(character: Model, kind: "twirl"|"whip"|"pull", time: number, power: number) that sets Motor6D.Transform on the arm/waist and is safe if joints are missing (call from PreSimulation like Aim does), and Web.hand(character): CFrame.

VERIFY: export PATH=/home/user/giocoroblox/.tools/bin:$PATH; stylua; luau-lsp analyze on the file as in scripts/check.sh (own sourcemap in /tmp/claude-0/s/345570782772/scratchpad if you need one); a headless client test which drives every method and asserts finite positions, constant instance count across 200 steps, stretch below a bound, cleanup. Build the test place in your own copy under /tmp/claude-0/s/345570782772/scratchpad/webcopy; see .claude/skills/rbx-headless/SKILL.md; the CPU is shared with other simulations: do not kill them. Take a contact sheet of screenshots if the simulator renders Beams/parts and look at it; fix what looks bad.

REPORT (max 35 lines): final API signatures, instance counts full/light, how Aim/Trip should call it, what was seen vs not verifiable without real Roblox.

## Aggiunta

Style rule from the user for the rest of your assignment: smallest complete change. Reuse existing helpers, no options or layers nobody asked for, one small test file. Never cut the visual quality, accessibility (Ui.calm) or low-end device handling that RETE.md asks for. The scope is unchanged.

## Aggiunta

Excellent net. Next task: put it into the real throw, steps 1-6 of lavoro/RETE.md (binding; rules 1-7 too). Work in the live tree, smallest complete change, delete the old thrown-object paths instead of leaving them.
YOU OWN: src/client/{Aim,Trip,Cinematic,Moments,Effects,Web}.luau, new files if a part deserves one (e.g. Present.luau), and their client tests. NOT yours: src/shared, src/server (core agent, still running: read its current Rules/Net/Config, message agent ac11833fc157ebb8e if you need a field), Births/Reveals (capture agent, starting now), all UI files including TripHud, Hud, Goal, Brake, Ui (agent a449597c622111ef4; ask it for TripHud changes).
SCOPE
1. Aim: cowboy twirl over the head, faster with power, shimmer at PERFECT, whip on release, arm and net in sync; other players see it (Web light=true for theirs, reuse the existing replication; if a new field is needed ask core). No save.next model anywhere.
2. Flight: net through tunnel and Big Bang, then the eras of the single timeline oldest to newest, years falling to zero, luck orbs as today, the rope trailing.
3. The present, only when the throw goes beyond the last past era: time slows, a tear opens in the REAL sky of the plaza in front of the player and behind the portal; third-person camera behind/above the net with the player's own avatar visible below looking up at it (head/torso turned, real character, not a copy, controls restored afterwards); a loop, then a dive into the BACK of the portal and into the future eras. About 3-4 s the first time, about 1.5 s afterwards. First crossing ever: "???" shatters and reveals the future; before that nothing about the future may show. Must work with streaming, a dead or respawned character, a crowd, shutdown mid-flight, and must restore the camera, FOV and lighting on every exit path.
4. Grab in the arrival era: net opens, ONE shadow equal for all creatures, closes, silence, heartbeat, tense rope. Recovery: rope pulls back, portal shakes, net comes out swollen and kicking. A multi-throw is several creatures in one net.
5. Hand over to Births at the current hatching place and moment, passing the live net in `sack` state (add one field `net` to what you already pass); Births bursts and destroys it. If it is skipped, you destroy it. Agree details with the capture agent through this contract only.
Keep: SKIP, short duplicates (total not longer than today), Ui.calm() (no camera loops, no shake, no flashes), Alive.light, no per-frame allocation storms, existing sounds only (Audio.luau cues, reuse suitable ones), auto-throw rhythm unchanged, saving/rewards independent from the animation.
VERIFY: own copy in scratchpad, at most ONE simulator at a time (CPU is shared by 4 agents), existing tests for aim/flight/cinematic adapted to the new behaviour without weakening checks, one new test: throw that stays in the past, first crossing, later crossing, skip at each stage, character death in the interlude, camera restored. If core or UI files are momentarily broken, wait for a consistent state rather than editing them. Do not commit or publish.
REPORT max 40 lines: what changed, timings per step, tests with results, what must be seen in Studio, what you need from others.

## Aggiunta

Colour script for the throw: read lavoro/COLORE.md (short, binding). For you: rows lasso, run, present, grab, recovery. Use the existing Lens.look moods (you now also own src/client/Lens.luau; adjust or add moods there, no second system), darken around the subject instead of brightening it, net and orbs in the colour opposite to the current era's tint, particles never over the subject. Hand the scene to the capture with the recovery mood on; the capture agent takes over from there and calls Lens.look() at the end. On every skip/abort path the plaza colours come back.

## Ultime cose dette (non verificate)

- Sack kicks now read clearly. Final confirmation run on the finished files, plus the format check and a check that nothing else was touched.
- Core already has `cross`, `present` and `crossed` in its show timings. Let me read those and the remaining key sections.
