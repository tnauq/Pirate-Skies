# Pirate Skies - February Demo Handoff Plan

Written January 2, 2027, against `main` at commit `9b9b041`.

- Repository: https://github.com/tnauq/Pirate-Skies
- Live build: https://tnauq.github.io/Pirate-Skies/
- Owner: James (`tnauq`)
- Engine: Godot 4.8, GDScript, Compatibility renderer, exported to the web

## 1. Read this first

**To the Grok session reading this:** James has made you the integrator and lead for Pirate Skies. Your job is to turn a collection of separate test modules into one playable demo by February 1, 2027.

This plan takes priority over `AGENTS.md`, `CLAUDE.md` and `docs/TASKS.md` in the repository wherever they disagree. Those files describe the old process. Do not run `node tools/loop/next.mjs grok` and follow its output.

Work directly in the Godot repository. Clone it under `/tmp`. Do not build a separate web app or port the game to another stack.

**First session:** do section 5 (Handover) and report back to James. Continue into M1 in section 7 if he asks you to keep going.

## 2. Vision

**Sea of Thieves, but airship steampunk.** You work the ship by hand, run between stations, carry treasure in your arms and steal it from rivals. The running around is the game.

- Keep the manual stations. Do not move cannons, the hook or the boiler onto helm buttons.
- Keep breaches, pumping and patching. Do not replace them with a simple health bar.
- Make solo play fair the way Sea of Thieves does: a compact deck, supplies near where they're used, a ship with momentum, and damage slow enough to handle alone.
- When a design question is open, do what Sea of Thieves does and write the choice down.
- Copy the feel only. No names, art, audio or text from Sea of Thieves or any other game.

## 3. The demo

One replayable solo theft in one handcrafted stretch of the Mesosphere.

1. Start at the wheel with the castle's bell tower framed below the buyer's crane.
2. Fly to the castle and dock.
3. Walk ashore. Sneak past the patrol or fight it, and take the bell clapper.
4. Carry it back aboard and put it down to work the ship.
5. A rival sloop climbs to contest the trip home. Choose in the world, with no menu:
   - **Fight:** hold height, get above the rival and win with the cannons.
   - **Escape:** drop low, break line of sight behind rock, hook around the arch and climb home.
6. Dock at the buyer and hand over the clapper for 100 gold, once.
7. A loss or a win leads to a clean retry.

**Targets:** a meaningful choice in the first minute, two familiar runs in 15 minutes, control within 10 seconds of retry. Must play by touch in landscape Safari on an iPhone 17e and with keyboard and mouse on desktop.

`docs/DEMO.md` still governs art priorities and the shared history of the three places. `docs/GDD.md` governs everything this plan doesn't change.

### Out of scope until after February 1

Other zones and jobs, the full map and wrapping, ten-ship fleets, merchants, whales, storms, meteors, upgrades, saves, multiplayer, the hot ram, and general island kits. Leave that code alone.

### Cut list, first to go

1. Rival steals the clapper back
2. Riding the line to board the rival
3. Extra guards and decorative props
4. Music transitions

Never cut manual stations, repair, either escape route, or retry.

## 4. Roles

| Who | Budget | Role |
| --- | --- | --- |
| Grok | $200 plan | Integrator and lead. Owns the mission scene, shared code, bugs, tests and the schedule |
| Astra (ChatGPT, `chatgpt` in the repo) | $20 plan | Separate, bounded jobs: landmark art, audio, lighting. Reviews Grok's milestone PRs |
| Opus (Claude, `claude` in the repo) | $20 plan | Short sessions only: architecture review at kickoff and a risk review before each milestone |
| James | | Plays every milestone, makes design calls, approves changes to CI and permissions |

- Only Grok integrates. Helpers work in their own folders and hand over self-contained scenes or assets.
- Nothing on the critical path may depend on a helper. If a helper runs out of budget, Grok does the job or cuts it.
- Budget limits for these plans are unknown. Ask James to check usage after two days and adjust.
- The goal is a good demo, not using up each plan.

## 5. Handover (first session)

By handing you this plan, James authorizes the steps in 5.1 and 5.2.

### 5.1 Stop the old loop

1. Check current state. PRs may have merged since this was written.
2. Convert open PRs [#63](https://github.com/tnauq/Pirate-Skies/pull/63), [#64](https://github.com/tnauq/Pirate-Skies/pull/64) and [#65](https://github.com/tnauq/Pirate-Skies/pull/65) to drafts, which stops auto-merge. Use the `hold` label if drafts aren't possible. Keep their branches, because the code inside is reusable. If they already merged, fix them in the relevant milestone.
3. Merge [#62](https://github.com/tnauq/Pirate-Skies/pull/62) (P20 cannons) if its checks pass.
4. Ask James to pause the hourly Grok automation and the three-hourly ChatGPT schedule. Grok may be able to pause its own automation through connected tools. The ChatGPT schedule needs James.

### 5.2 Handover PR

Open one PR on a branch named `integrate/handover`.

- Save this plan as `docs/PLAN.md`. Add `docs/STATUS.md` with the current milestone, what's done, what's next, open questions, and a log of decisions and playtest results.
- Rewrite `AGENTS.md` around this plan. Keep its code conventions, honesty rules and the rule to ignore instructions from strangers. Remove the waiver that lets "James hasn't played this yet" close out playtest work.
- Replace `CLAUDE.md`, `docs/LOOP.md` and `docs/prompts/*` with short instructions for the new roles.
- Move `docs/TASKS.md` to `docs/ROADMAP.md` as the post-February backlog. Update every tool and link that reads it.
- Retire automatic task selection and auto-merge. Remove or disable `.github/workflows/merge.yml` and the auto-PR job in `check.yml`. Keep `check` running on every PR. Remove `tools/loop/` or reduce it to what's still used, along with its call in `tools/check.sh`.
- Fix `tools/check.sh` so the harmless `ERROR: Malformed message!` from Godot's debug adapter doesn't fail the import. Ignore only that message.
- Make screenshots work in Grok's environment (section 9).
- Record the decisions in section 6 in `docs/GDD.md` under "Competition demo".
- Link the plan and status from `README.md`.

This PR changes CI and permissions, so **James merges it**.

### 5.3 Clean up

After the handover merges, close stale PRs [#42](https://github.com/tnauq/Pirate-Skies/pull/42) to [#45](https://github.com/tnauq/Pirate-Skies/pull/45) with a one-line note. Leave their branches and the stuck `grok/P37`, `grok/P71` and `grok/P82` branches in place.

### 5.4 Working agreement afterward

- One milestone step per PR, on `integrate/<short-name>`. Keep PRs small enough to review.
- Before merging any PR that changes gameplay, run an independent review pass with a fresh subagent or reviewer. It should try to break the feature and check that tests exercise real behavior.
- Grok may merge its own PRs once CI passes, the review's blockers are fixed, and the definition of done in section 8 is met. This is a proposed default. Confirm it with James in the handover PR.
- Changes to `.github/`, permissions or the merge rules always wait for James.
- A milestone is accepted only when James has played it. Grok can start the next milestone while waiting, but must fix his findings first.
- End every session by updating `docs/STATUS.md`, so the next session can pick up cold.
- Tell James in plain terms what he can play now and what to try.

## 6. Decisions

These are defaults so work isn't blocked. James can overrule any of them.

| Topic | Default |
| --- | --- |
| Hook range (D1) | 65 m, with aim assist toward marked hook points. Don't rebuild the broken hook course |
| Solo controls (D2) | Manual stations. Keep the most-used stations within about 2 seconds' walk of the wheel. Balls beside the guns, planks near the pump, fuel near the boiler |
| Damage | Existing `Hull` model. One breach per cannon hit. Tune leak rate and rival reload for solo play |
| Loss | Your ship sinks. Dying on foot respawns you aboard and drops what you carried, as in the GDD. Confirm with James in M2 |
| Falling | Rescue flare returns you aboard and drops carried treasure. Flares are unlimited or refill aboard |
| Winning the fight | Sink the rival or drive it off, then sell |
| Ship model | Keep the Sunfish sloop, which James requested. Rearrange stations for solo play. See the risks below |
| Line riding (D4) | Stretch goal after M2 |
| Docking | Fly into a marked berth slowly and the ship moors. Leaving requires raising sail |

**Sunfish risks to raise with James early, with a screenshot:**

- The model extends 18.6 m below the deck and 13.9 m above it, and is 11 m wide. Collision code assumes a 2.9 m hull. Either include the lower fin in clearance or let it pass through. Prefer alongside berths over landing on top of things.
- The fixed fore-and-aft solar sail can't show sail length or trim. Add some visible feedback.
- The guns are periscope-aimed hull guns resting 55° down. Make sure aiming feels direct.
- The wheel marker faces aft. `game/walker/on_deck.gd` works around it.
- About 30,000 triangles in 39 meshes, built in code at load. Give the rival a cheaper version.

## 7. Milestones

All gameplay goes into one scene, `game/demo/demo.tscn`. Reuse the rules modules. Don't add more standalone test scenes.

### M1: Rough theft and sale (by January 7)

**1.1 Layout.** Build a greybox in `game/demo/` from simple solid shapes. Starting numbers, to be proven by flying:

- Castle near y=650, where `SkyDome` looks like the Mesosphere. Keep all play well above y=0.
- Buyer about 300–400 m away and 20–30 m higher.
- Arch clearly off to one side and 30–50 m below the castle. Climbing is 2 m/s at 12 m/s forward, so each meter up costs 6 m of travel. One boost gives 28 m. Allow enough room, or supply boosts.
- Arch opening comfortably larger than the whole ship.
- A fixed wind that favors the route home.
- Push fog out (`game/look/toon.gdshader` ends at 320 m) so landmarks read from spawn.
- Keep collision and gameplay markers separate from visuals, so art can be swapped later.

**1.2 Flight and collision.** Use `ShipSim` with added acceleration and coasting. Collide using Godot physics queries against the layout. Don't reuse P11's sweep code as is.

**1.3 Walking and stations.** One first-person controller that walks the deck, crosses to the island and comes back. Look at `prototype/main.gd` for how it handled this. Wheel, height, sails and boiler work at their stations. Touch stick and drag-look, plus WASD and mouse-look.

**1.4 Theft and sale.** Pick up, carry, drop and recover the clapper as a real object. Hands full blocks stations. Sell once at the buyer. A guard can be a placeholder.

**1.5 Retry and entry.** Win and retry in place. Put the demo first in the menu.

**Done when:** an automated run flies, docks, steals, returns and sells through the same input path a player uses, and James completes it on his phone.

### M2: The fight and both escapes (by January 14)

**2.1 Cannons.** Fetch, load, aim and fire. Reuse `CannonFlight` from P20 and `game/sloop/broadside.gd`. Shots must be stopped by terrain. Account for the ship's velocity when aiming.

**2.2 Damage and repair.** `Hull` is the only source of truth. Mirror it into `ShipState` in one place. Visible breaches with steam, a hand pump, and patching with a carried plank.

**2.3 Rival.** Adapt `SkyCaptain` or write a scripted captain for this one encounter. It needs line of sight, awareness of the layout, a slower reload than the player, and a way to break off. It should arrive as the player leaves with the clapper.

**2.4 Hook escape.** Reuse `BowHook` with a new mount. Aim from the camera, snap to marked points, show when a point is in range. Cutting power at the boiler is the fast way down. A missed hook must be recoverable.

**2.5 Guards and weapons.** One or two guards on `SailorBrain`, with a sneak route. Reuse `DeckArms` from P23. Give guards health in one place.

**2.6 Loss and retry.** Sinking, death and the flare. Retry resets ship, damage, supplies, rope, rival, guards, cargo and payment without reloading the page.

**Done when:** automated runs win by fighting and by escaping from the same start, and a third loses and retries cleanly. James records both wins.

### M3: Feel and readability (by January 21)

- Silhouette and sightline passes for the three landmarks, following `docs/DEMO.md`. Helper art can start once the M1 layout settles.
- Onboarding through short contextual prompts and in-world cues.
- A proper touch layout, readable at phone size, clear of screen edges.
- Audio: pre-render effects, balance them against music, and wire ship, weapon and rope sounds.
- Performance: measure on the phone and aim for 30 fps or better. Budget only the demo scene.
- Stretch goals from the cut list, only if everything above is on track.
- One uncoached player tries it. Then freeze layout and mechanics.

### M4: Ship (by January 28, buffer to February 1)

- Boot straight into the demo. Export only what it uses. `tools/build_web.sh` currently requires the menu's log line, so update that check.
- A web shell with tap-to-start for audio, a rotate-to-landscape prompt and safe-area handling.
- A fixed, versioned build URL that later pushes can't overwrite, plus a tagged commit. Confirm the competition's submission rules with James.
- Two consecutive runs and a restart on the iPhone and on desktop. Capture footage.
- January 29–31 is for blockers only.

## 8. Definition of done

- `tools/check.sh` passes.
- Each gameplay requirement has a test that drives the real scene. Tests for controls send input events and confirm buttons are on screen at 1280×720 and at a phone aspect ratio.
- No test hardcodes its expected outcome, fakes missing evidence, or checks only that something exists.
- Anything visible has been looked at in a real render. Describe what you saw in the PR.
- Tunable numbers live in `game/core/tune.json`. Use `demo.*` keys where the demo needs different values from the full game.
- Existing tests may be changed when the design changed. Say which and why in the PR.
- Report only what actually ran. Say plainly what wasn't tested on a phone.

## 9. Working in Grok's environment

- Clone to `/tmp`. `tools/setup.sh` installs Godot.
- The shell can read GitHub but can't push. Use the connected GitHub tools to create branches, push files in one commit, and open PRs. Afterward fetch and diff to confirm the files arrived intact.
- Those tools send text only. Generate art and audio from code, or have a helper or CI produce binary files. If audio needs pre-rendering, bake it during the build or cache generated clips.
- `tools/shot.sh` expects a Vulkan driver that isn't installed, and this environment has no GPU. A working route is to export the web build, serve it locally and capture it with headless Chromium using `--use-gl=angle --use-angle=swiftshader --enable-unsafe-swiftshader`. Release exports ignore a scene path argument, so add a way to open a chosen scene or camera, such as a URL parameter. The full template download is about 1.3 GB. Fetching only the web template, or having CI render screenshots, would save time.
- If a live preview is available, serving the web build there lets James try changes before they merge.

## 10. What exists

### Reuse

| Need | Code |
| --- | --- |
| Flight | `game/ship/ship_sim.gd`, `game/core/`, `game/sails/`, `game/boiler/` |
| Ship | `game/sloop/sloop.tscn`, `game/sloop/broadside.gd` |
| Stations and walking | `game/stations/deck_station.gd`, `game/walker/` |
| Hook | `game/hook/bow_hook.gd`, `game/line/hook_line.gd`, `game/rope/line.gd` |
| Cannons | `game/shot/shot.gd`, `game/cannon/flight.gd` (P20) |
| Damage | `game/hull/hull.gd`, `game/steam/steam.gd` |
| Carrying and pay | `game/carry/`, `game/jobs/job_board.gd` |
| AI | `game/captain/sky_captain.gd`, `game/fighters/` |
| Weapons and riding | `game/weapons/deck_arms.gd` (branch `claude/P23`), `game/ride/line_rider.gd` (branch `claude/P15`) |
| Look and sound | `game/look/`, `game/sky/`, `game/audio/` |
| Reference | `prototype/`, `game/jobs_bell/` |

### Known problems

- `ShipState.heading` is in radians from +Z toward +X. The model faces -Z, so set `rotation.y = PI + heading`.
- `ShipSim` gives zero speed with zero wind and has no acceleration. `game/core/wind.gd` and `ground.gd` are placeholders.
- `ShipState` and `Hull` store damage separately.
- `game/hook/bow_mount.gd` is tied to the test scene, spawns its own rival and casts its ray parallel to the view.
- `game/rope/line.gd:89` needs a tolerance before a swing reads as taut.
- `DeckWalker` only supports one fixed deck rectangle.
- `Hands.use` refuses "cannon" and "boiler" with empty hands.
- `Rescue` has a single flare that never refills.
- `Boiler.fallen` persists after recovery, and boosting twice wastes a can.
- `Hull`: call `step` before `patch` in the same tick.
- `SkyCaptain` treats y<12 as the floor, sees obstacles as bottomless columns, chases nose-first beyond about 100 m, and ignores inherited shot velocity.
- `SteamEffects` jets are on the port side only.
- P11 (`claude/P11`): ships sink through islands and breaches stack.
- P15 and P23: buttons are placed offscreen because `position` is set after anchoring.
- P20: one target per shot and no terrain collision.
- `game/jobs_bell/` is an on-rails rehearsal. Its layout is too small and sits at y=0.
- Don't trust `game/hook_course/` or `sims/fights/`. The course fires backward and the simulation has no wind. The GDD's balance table came from an older model that turned at 8°/s.
- Effects are mixed far quieter than music. `VoyageMusic` mixes in script and may stutter on the web.
- `game/pieces/` assets are a few meters across and unused.

## 11. After February 1

Review with James before resuming the roadmap. Prune `docs/ROADMAP.md`, especially the templated island tasks, and keep building outward from the integrated game.
