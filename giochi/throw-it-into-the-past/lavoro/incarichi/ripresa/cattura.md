# cattura (adadb27d2c801bc7b)

Per ripartire: SendMessage a `adadb27d2c801bc7b`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

Roblox game (Luau --!strict, Rojo; not web or React Native). Repo /home/user/giocoroblox, game giochi/throw-it-into-the-past. Task: the CAPTURE, step 7 of lavoro/RETE.md (binding design, read it first; also CLAUDE.md and .claude/skills/risparmio/SKILL.md for cheap navigation, .claude/skills/roblox-animation-vfx/SKILL.md).

The player now throws a time net. When it comes back out of the portal it is a swollen sack that kicks, with an unknown creature inside. Today a creature hatches from an egg/capsule in src/client/Births.luau (six hatchings) with src/client/Reveals.luau (the "1 IN N" number animation). Replace the egg with the net and keep the six hatchings as six different captures.

YOU OWN only src/client/Births.luau, src/client/Reveals.luau and their client tests (births-*, crack, and similar). Other agents are working at once: net/aim/flight (Aim, Trip, Cinematic, Moments, Effects, Web), UI (Hud, Ui and windows), core (src/shared, src/server). Read their files, never edit them.

CONTRACT: Cinematic calls Births as today, at today's place and moment, with one extra optional field `net` = a live Web.Net (src/client/Web.luau, read its header) in `sack` state. You drive it: sack(at, radius, struggle, time) with growing struggle, then burst(share), then destroy(). CFrame UpVector points where the rope pulls; keep the same radius; the open net spans about 3x radius. If `net` is nil (previews, other callers), create your own with Web.new. Always destroyed on every exit path, including skip and interruption.

DIRECTION: suspense first. Until the burst nobody can tell creature, colour, rarity, size or treasure: same dark shape, same sounds. Then a capture beat: three struggles with a heartbeat, the last with a held breath, light leaking through the mesh, the net bursts and the creature leaps out, lands, poses with the treasure it carries (the object part of its key), name, then "1 IN N". The light leaking may hint at rarity only in the last instant, like a drum roll, never false. STANDING RULE of the owner: the "1 IN N" number has its own animation playing with the capture, and the bigger N, the richer, longer and more beautiful it is; never plain text that just appears. Keep that and improve it where cheap. A multi-throw is several creatures in one net: they burst out together, best one last.
Keep: total length not longer than today, short version for duplicates, SKIP at any moment, Ui.calm() (no shake, no flashes, no spinning), Alive.light, saturated colours without white glare, screen centre free after the reveal, creature models unchanged, no new assets, existing sounds only, no per-frame allocation storms, 60 fps on cheap phones.
Smallest complete change: delete egg code no longer used (check every caller first), no options nobody asked for. Italian short comments that say only why; UI text in English, new texts listed in your report instead of editing lingue/.

VERIFY: export PATH=/home/user/giocoroblox/.tools/bin:$PATH; stylua, luau-lsp as in scripts/check.sh; build in your own copy under /tmp/claude-0/s/345570782772/scratchpad/birthcopy; run client tests with rbx-headless one at a time (the CPU is shared by 4 agents; do not kill other processes; a births test takes minutes). If src/shared or other files are momentarily broken, take them from git HEAD in your copy. Adapt tests to the new behaviour, never weaken or delete a check just to pass. The simulator does not draw 3D: check positions and state numerically and look at 2D screenshots. Do not commit, push or publish.

REPORT max 35 lines: what each of the six captures does, timings, tests with results, new texts, what must be seen in Studio, what you need from others.

## Aggiunta

Colour script for the capture: read lavoro/COLORE.md (short, binding). You receive the scene dark with the recovery mood (Lens.look, src/client/Lens.luau is owned by the flight agent: call it, ask it for a new mood if needed). Before the burst: one cold dark tint, same for every rarity. At the burst: the rarity colour explodes and "1 IN N" is the warmest, strongest contrast on screen; particles in the scene tint, creature in the opposite colour, nothing over it. Higher N = longer darker silence before, richer colour after, inside today's durations. End, skip and abort all give back the plaza colours with Lens.look().

## Ultime cose dette (non verificate)

- Cinematic is now being changed by the flight agent; checking that my side fits.
