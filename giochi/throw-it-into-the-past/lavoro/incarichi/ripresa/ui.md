# ui (a449597c622111ef4)

Per ripartire: SendMessage a `a449597c622111ef4`; se non esiste più, un agente nuovo con questo file. Il codice già scritto è sul ramo.

## Incarico

Roblox game (Luau --!strict, Rojo), repo /home/user/giocoroblox, game giochi/throw-it-into-the-past. Redesign the whole interface to be beautiful, simple and minimal. Read first: lavoro/UI.md (binding spec), lavoro/RETE.md (the mechanic is changing: the player now throws a time NET, not objects), CLAUDE.md, .claude/skills/risparmio/SKILL.md (cheap navigation), .claude/skills/roblox-ui/SKILL.md. Look at the reference frames of the game the owner wants as inspiration: /tmp/claude-0/s/345570782772/scratchpad/ref/f150.png, f380.png, f260.png (aiming), f780.png and f1020.png/f1330.png (flight), f640.png (shop cards). Take layout, clarity and hierarchy, never copy artwork, icons, names or texts.

OWNERSHIP: you may edit src/client/{Ui,Hud,Icons,News,Offers,Profile,Tree,Voyage,Workshop,Stalls,TradeUi,Book,BagPanel,OwnerPanel,PenPanel,SeasonPanel,ShopPanel,PowerBar,TripHud,Pad,Tutorial}.luau, their client tests under tests/headless/client, lingue/testi.luau. Other agents are working at the same time: one edits src/shared, src/server and tests/*.luau (era order, single timeline past->present->future, "???" for the unknown future, removal of the second portal and of `ahead` arguments); one writes src/client/Web.luau. Never edit their files, nor Aim, Trip, Cinematic, Births, Reveals. If their API changes under you, adapt your files at the end. Do not commit, push, publish or run lingue/traduci.py.

HOW:
- Keep every existing icon (icon_* names in Icons.luau) and every function reachable. Fewer things on screen at once, not fewer features.
- Change the shared pieces in Ui.luau first (button, panel, tab, card, badge, title, spacing/type/colour constants) so all windows follow with few edits; then the HUD; then go through each window. Prefer deletion to addition; no new dependency, no options nobody asked for. Remove decorative patterns and duplicate labels.
- Keep Instance names used by tests and Tutorial/hints where the element still exists (Throw, Auto, BagUpgrade...); when an element moves or disappears, update Tutorial, hint arrows, Pad order and tests to the new behaviour. Never delete or weaken a check just to pass.
- Bag wording becomes net wording: "UPGRADE NET", "MY NET" etc.; the objects are now treasures which creatures carry. The next object to come out is secret now: remove every place that shows save.next or its model on the throw button; use the net instead.
- Past/future selector: a single list of ages. For the unknown future show "???". The core agent will provide a helper in Rules; until you see it, isolate that in one place.
- Progressive start (Config.unlocks) stays: a new player sees THROW! only, then the rest one at a time.
- Accessibility and devices: touch targets >= 44 px at 844x390, safe areas, mouse/touch/keyboard/gamepad, B closes, Ui.calm(), Alive.light, 60 fps on cheap phones (no per-frame churn), texts in 45 languages (longest about 130% of the English) without overflow. No gears anywhere. Screen centre always free. No pressure to buy; odds always reachable.
- New texts go to lingue/testi.luau; remove those no longer used only if certain.

VERIFY: export PATH=/home/user/giocoroblox/.tools/bin:$PATH; stylua, luau-lsp as in scripts/check.sh; build in your own copy under /tmp/claude-0/s/345570782772/scratchpad/uicopy and run single client tests with rbx-headless with --screenshots (see .claude/skills/rbx-headless/SKILL.md and scripts/check.sh). The simulator is slow (minutes per test) and shared: do not kill other processes, run at most 2 at a time, only the tests of what you touched, plus a small screenshot test for home, aim, flight, MENU, SHOP, BOOK, PETS, NET, SETTINGS on 844x390, 1024x768 and 1280x720. LOOK at the screenshots (the simulator's font is wider/overlapping and pictures can be missing: judge layout, hierarchy, overlaps, not glyphs) and iterate until the home screen reads in 3 seconds. Files of the core agent may be broken in between: if the build fails for that, copy src/shared and src/server from git HEAD into your copy.

REPORT (max 45 lines): what changed per screen, what moved where, paths of the best screenshots (one contact sheet per device in /tmp/claude-0/s/345570782772/scratchpad/ui/), tests run with results, leftovers waiting for the core API, anything not verified.

## Aggiunta

Yes: Brake.luau and Goal.luau are yours, full redesign per lavoro/UI.md. Also yours, but only the lines needed for the new Rules API: init.client.luau, Training.luau, Visit.luau. Remove dead paths (Hud.forward, Hud.turnWay, second portal) rather than stubbing them. Aim, Trip, Cinematic, Births and Reveals stay off limits: the flight and capture agents take them next. If a Rules helper you need is missing, list it in your report instead of adding it.

## Aggiunta

Three additions from the owner, same new design as lavoro/UI.md.
1. BUG, do it first: the Time Book is "bugged with exclamation marks". Reproduce it with a save of many unseen finds (also after a rebirth, a trade, an Owner grant, and with the new era order), screenshot before/after. Known pieces: Book.luau ~384 and ~441-458 (Book.unseen, Ui.badge(button)("!")), Ui.badge (a 0.4-size dot with the big icon_alert picture), Ui.symbol, Hud.setState filling Book.unseen. Fix the root cause: at most one small clean marker on a card that is really new, never covering the creature, cleared once seen and not coming back; the HUD button shows a number. Check every other "!" badge for the same defect. Add a test.
2. QUESTS: green CLAIM ALL button at the top, visible with 2+ rewards ready.
3. GIFTS: read lavoro/PREMI.md (binding, contains the API contract). New file src/client/Gifts.luau, one window with tabs FREE GIFTS, DAILY, WHEEL, SEASON PASS (move SeasonPanel in there; the shop keeps only the Premium purchase), one GIFTS button on the home screen, on the right above PETS, with the real countdown or CLAIM! and a number badge. Never opens by itself. Wheel: 8 slices with odds printed from Config, 4 s suspense, tap to skip, calm mode without rotation, stops on the server's slice; build it with frames/existing icons, no new asset. Season: free and premium rows, CLAIM and CLAIM ALL, days left. Day 7 chest shows its content, odds and the guarantee.
The core agent implements Rules/Config/Net/server for this right after its current task. Build against the contract; until it lands, use a local mock only in your uicopy, never in src. When it lands, run the real tests, including one client test for the GIFTS window (claim one, claim all, spin, pad navigation, 844x390). Existing icons only.

## Aggiunta

Confirmed: `save.presents`. PREMI.md is updated and the core agent has been told. Good catch; continue.

## Aggiunta

Another owner request for your files, after GIFTS. A shop agent is doing the server side now and will message you the exact remote shapes; wait for them.
- ShopPanel: for the owner every item shows FREE instead of the Robux price and is delivered at once, also when asset is 0 (other players still see SOON). The client sends the normal intent; the server decides.
- OwnerPanel: a GIVE PASS section: pick a player in the server or type a username, pick a pass with its icon, one clear confirm naming both, result message (given / already owned / not found). Same simple design, reachable by pad and touch.
- New catalogue entries may appear (x2 FORCE, a 9 Robux welcome item): the shop must lay out any number of cards.
Real product ids will replace asset = 0 at the end; prices then come from Roblox.

## Aggiunta

Colour rules for the UI you are building: read lavoro/COLORE.md (short, binding; it refines lavoro/UI.md). For you: one warm protagonist per screen (THROW! at home, the one main action in each window), everything else saturated but one step quieter; green confirm, red only close/remove; ready rewards lit, the rest quiet; never colour alone. Check it on your screenshots with a small throw-away script: greyscale + blur, the protagonist must still be the strongest contrast; report the result for home, MENU, SHOP, GIFTS, QUESTS. Fix through the shared constants in Ui.luau, not screen by screen.

## Aggiunta

OwnerPanel.luau is no longer yours: a dedicated agent rebuilds it (lavoro/OWNER.md), including GIVE PASS. If you already changed that file, leave it in a consistent state and stop. It may ask you for a small place on the home screen for one running-buff icon with timer (edge, never the centre) and for a FEEDBACK entry in SETTINGS. Everything else in your list stays yours.

## Ultime cose dette (non verificate)

- The HUD rewrite didn't run, so I'll come back to it. First, the Book bug.
- Shop accepts a `tab` parameter already. Writing Gifts.
- OwnerPanel is now off my list: my edit there is complete and type-checks, so I'm leaving it as it is. I'll carry on with the rest.
