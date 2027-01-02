# Tasks

Through February 1, 2027, follow the [demo scope](DEMO.md) and [claim priorities](../AGENTS.md#february-1-competition-focus). The island kit, first 16 places and regional batches remain future work. P24 and P28 use one compact mission space.

Every task has one owner, and nobody takes one from another list. Agents: don't read this whole file. `node tools/loop/next.mjs grok` prints your next task, and `chatgpt` or `claude` print theirs.

- **Needs** are finished when `docs/done/<ID>.md` is on main.
- **Folder** is the only place the task may change, plus the same folder under `tests/` and its own note. Claude's list may also change shared files.
- **Read** names the parts of `docs/GDD.md` that matter. Skip the rest.
- Numbers in backquotes, such as `hull.sunk`, are names in `game/core/tune.json`. Read them with `Tune.number()`, and never write the value in a script.
- D1 to D4 are questions for James. His answer goes into `docs/done/` and into the GDD.

## Shared pieces

P01 writes these in `game/core/`. Tasks that don't need P01 are pure rules with their own functions, so they can be built before it. P01 calls them once both are in.

| Piece | What it holds |
| --- | --- |
| `Tune` | Every number a playtest might change. Already there. |
| `ShipInput` | What a captain is doing this tick: wheel, height lever, sail length and angle, boost, cut, restore. People, computer captains and tests all fill in the same one. |
| `ShipState` | What anyone may know about a ship: place, speed, heading, power, how far it has fallen, pressure, breaches, cargo and fitted upgrades |
| `ShipSim` | `step(state, input, wind, dt)` moves a ship by one tick |
| `Wind` | `at(place, seconds)`. The stand-in blows steadily from the north. |
| `Ground` | How far it is to what's under a ship and what's ahead of it. The stand-in is flat lava with one spire. |
| `Station` | Something on deck you take hold of, use and let go of |
| `HitReport` | Who hit whom, where, and what it does to pressure and breaches |
| `HookTarget` | Anything solid: where the hook holds, how it moves and how heavy it is |

## Stage 1: Flight

What it must show: one person can stop, climb, descend and land safely.

### P01 Shared pieces, and a ship you can fly

- **Owner:** Claude
- **Needs:** nothing
- **Folder:** `game/core/` and `game/ship/` and `game/main/`
- **Read:** The ship, Changing height, Build plan

Build:

- The shared pieces in the table above, each with a stand-in and a test.
- `ShipSim.step()`: one physics tick of flight from a `ShipState`, a `ShipInput` and the wind. It has no nodes in it, so the game and the simulations run the same code.
- The sloop from `prototype/` on top of it, with a deck to stand on, a wheel, a height lever and sails that work by length.
- Touch controls good enough to test on an iPhone, plus keyboard and mouse.
- `play/first_flight.tscn`: flat lava, one basalt spire and three islands.

Done when:

- With full sails and the wind behind, the ship does 12 m/s, climbs at 2 m/s and descends at 4 m/s. At half speed it climbs and descends half as fast.
- A stopped ship holds its height to within 1 cm for 5 minutes.
- The wheel stays where it's left and has a notch at centre.
- Simulating 1,000 seconds of flight takes under 2 seconds.
- It opens in a phone browser, and the owner has flown it.

### P02 Map maths

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/chart/`
- **Read:** Map size

Build:

- `class_name Wrap`, all static functions. The map is a square `world.side` across that wraps east to west and north to south. Height never wraps.
- `offset(from: Vector3, to: Vector3) -> Vector3`: the shortest way there. `home(at: Vector3) -> Vector3`: the same place, inside the map.
- `bearing(from: Vector3, to: Vector3) -> float`: degrees clockwise from north, which is -Z.
- `minutes(from: Vector3, to: Vector3) -> float` at `ship.cruise`, and `climb_minutes(from: Vector3, to: Vector3) -> float` at `ship.climb` or `ship.descend`.

Done when:

- Two places 50 m either side of the east edge are 100 m apart.
- For 10,000 random pairs, the offset is never longer than half the map along either axis, and there and back adds up to zero within 1 cm.
- North, east, south and west are 0, 90, 180 and 270 degrees, across an edge too.
- Going up 120 m takes 1 minute. Going down 120 m takes half a minute.

### P03 Sails and wind

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/sails/`
- **Read:** The ship, Changing height

Build:

- `class_name Sails`, all static functions. `drive(length: float, sail_angle: float, wind_angle: float) -> float` is the share of full speed, from 0 to 1. Length runs from 0, furled, to 1. Angles are degrees from the bow, and `wind_angle` is the way the wind is blowing.
- The sail turns `sails.turn` degrees each way and pulls best facing the wind squarely. With the wind dead ahead no angle helps, and full sails give `sails.headwind` of full speed.
- `best_angle(wind_angle: float) -> float`.

Done when:

- Full sails, wind behind and the sail straight give 1.0. Furled sails give 0.
- With the wind 30 degrees off the stern, turning the sail 30 degrees gives more than leaving it straight.
- With the wind dead ahead, every sail angle gives 0.5 within 0.01.
- For every wind in 5 degree steps, no sail angle in 1 degree steps beats `best_angle`.
- Turning the sail 1 degree never changes the drive by more than 0.05.

### P04 The boiler

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/boiler/`
- **Read:** Changing height

Build:

- `class_name Boiler extends RefCounted`. Its power is on, cut or restarting. `cut()`, `restore()`, `boost(cans: int) -> bool`, and `step(dt: float) -> float`, which returns the up or down speed it adds.
- With the power cut, the ship falls faster by `boiler.fall_pull` each second, up to `boiler.fall_speed`. After `restore()` it keeps falling for `boiler.restart_seconds`, then slows by `boiler.brake` each second.
- A boost burns one can and lifts at `boiler.boost_speed` for `boiler.boost_seconds`, even when stopped. It returns false, and burns nothing, with no cans or no power.
- `warning(gap: float) -> int`: 0 for quiet, 1 for the whistle, 2 for the urgent alarm, and only while falling. The caller measures `gap`, the meters to the ground ahead.
- `fallen: float`, meters dropped since the power was cut. The hot ram uses it.

Done when:

- From full fall speed the ship stops 28 m after `restore()`, within 0.3 m.
- One boost lifts a stopped ship 28 m, within 0.3 m.
- The whistle starts at 56 m and the alarm at 35 m. At full fall speed, restoring 1.9 seconds after the whistle starts stops the ship above the ground, and 2.2 seconds after doesn't.
- A refused boost changes nothing.

### P05 The look

- **Owner:** ChatGPT
- **Needs:** nothing
- **Folder:** `game/look/`
- **Read:** The world

Build:

- Colors and materials for the four zones, one resource each: main colors, shadow color and fog. Start from the toon shader in `prototype/`.
- `class_name LowPoly`: builds a flat-shaded mesh and a matching collision shape from corner points, so other tasks can make pieces in plain script.
- Three sample pieces for each zone. They set the standard for every piece that comes after.
- `play/samples.tscn` shows all twelve.

Done when:

- The pull request has one picture of all four sets. Each zone can be told apart without its label.
- Every sample piece has one material and under 500 triangles.
- Everything draws in the browser's renderer, with no shader errors in `tools/shot.sh`.

### P06 The sloop

- **Owner:** ChatGPT
- **Needs:** P05
- **Folder:** `game/sloop/`
- **Read:** The ship

Build:

- The ship's model, built with `LowPoly`: hull, deck, mast, sail and ropes.
- A named marker for each station, showing where you stand and what you hold: wheel, height lever, sail ropes, boiler, a cannon on each side, hand pump and bow hook. Barrels for cannonballs, planks and fuel cans.
- Simple collision shapes, separate for walking and for being hit.
- `play/sloop.tscn`: a slow look around it.

Done when:

- Every station can be reached on foot without jumping, and no two are closer than 1.5 m.
- The note has a table of the walking time between every two stations at 4 m/s.
- In a picture from 300 m away, the sail and hull are still easy to read.

### P07 Sky and clouds

- **Owner:** ChatGPT
- **Needs:** P05
- **Folder:** `game/sky/`
- **Read:** The world

Build:

- One sky that changes with height: lava haze, jungle air, bright cloud tops, then black with stars. The change is gradual.
- Clouds you can fly through and lose sight of a ship in, cheap enough for a phone.
- `class_name SkyDome` with `set_height(meters: float)`. `play/sky.tscn` with a slider for height.

Done when:

- The pull request has five pictures from the bottom to the top.
- Moving the slider 1% never makes a visible jump.
- Clouds use at most 4 draw calls and no real-time shadows.

### P08 Lava and plumes

- **Owner:** ChatGPT
- **Needs:** P05
- **Folder:** `game/lava/`
- **Read:** The world

Build:

- A lava sea that looks alive from 20 m and from 800 m, basalt spires, and magma plumes with a rumble and sparks first.
- `Plume.warn(seconds: float)` and `Plume.burst()`, and a signal when the burst starts to hurt.
- `play/lava.tscn`.

Done when:

- The warning can be seen from 150 m in a picture, and always comes at least 2 seconds before the burst.
- No repeating pattern shows in a picture from 800 m.

### P09 Ship sounds

- **Owner:** ChatGPT
- **Needs:** nothing
- **Folder:** `game/audio/ship/`
- **Read:** Changing height, Hot ram

Build:

- Wind that follows speed, creaking wood, wheel, lever, sail ropes, footsteps, hand pump, patching, boiler, boost, and the hush when the power is cut.
- Three warnings: the whistle at 56 m, the urgent alarm at 35 m, and the vent's shriek, which starts the moment a drop begins.
- `class_name ShipSounds`, one function for each. `play/ship_sounds.tscn` with a button for each.

Done when:

- The three warnings sit in different pitch ranges, listed in the note, so they can't be mixed up.
- Loops join without a click. No peak goes above -1 dB. Everything together is under 3 MB.
- `credits.md` in the folder says how each sound was made.

### P10 Walking the deck and working the stations

- **Owner:** Claude
- **Needs:** P01, P06
- **Folder:** `game/walker/` and `game/stations/`
- **Read:** The ship

Build:

- First person on a deck that climbs, turns and tilts. You take hold of a station, use it and let go.
- The base for every station, and the wheel, height lever, sail ropes and boiler built on it.

Done when:

- Standing still for a minute on a ship that is turning and climbing, you drift less than 5 cm.
- Let go of the wheel or the lever and it stays as it was.
- Power can be cut and restored only at the boiler.
- You can walk off the edge, and then you fall.
- Every station works by touch, and by keyboard and mouse.

### P11 Landing and bumping

- **Owner:** Claude
- **Needs:** P01
- **Folder:** `game/contact/`
- **Read:** Changing height, Tests to run in each stage

Build:

- Ships against islands and against each other.
- The real `Ground`: what's under the ship and what's ahead of it, for the whistle and the alarm.

Done when:

- Miss a ram, then restore power at the whistle: the ship is saved over flat lava and over a sloped spire.
- Two hulls closing at 26 m/s never pass through each other.
- A gentle landing at 1 m/s does no damage.

### P12 Flight course

- **Owner:** Grok
- **Needs:** P01, P04, P11
- **Folder:** `game/flight_course/`
- **Read:** Tests to run in each stage

Build:

- `play/flight_course.tscn`: stop inside a box, climb through three gates, drop and stop above the lava, then land on a dock. Each part shows its time and the smallest gap to the ground.
- A recorded list of `ShipInput` that finishes each part, for the test.

Done when:

- The recorded captain finishes all four parts, and the test proves it.
- Going wrong on purpose, such as restoring power too late, fails that part.

## Stage 2: The hook

What it must show: early and late releases land in different places.

### P13 Line maths

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/line/`
- **Read:** The grappling hook

Build:

- `class_name HookLine extends RefCounted`. `attach(from: Vector3, to: Vector3) -> bool` works within `hook.reach`, measured in a straight line. `pull(at: Vector3, velocity: Vector3, anchor: Vector3, dt: float) -> Vector3` returns the new velocity. `cut()` lets go.
- A slack line does nothing. A tight one takes away only the motion that would stretch it.

Done when:

- With the line slack, the velocity doesn't change at all.
- Swinging for 20 seconds never goes more than 1% past the line's length and never gains more than 1% speed.
- At 12 m/s on a 60 m line, letting go half a second later changes the heading by 5 to 7 degrees.
- It attaches at exactly the reach, and not 1 m past it.

### P14 The bow hook

- **Owner:** Claude
- **Needs:** P01, P13
- **Folder:** `game/hook/`
- **Read:** The grappling hook

Build:

- Fire it from the bow, and it holds on to anything solid, including moving ships. The ship whips around what it holds.
- `HookTarget` for everything that can be hooked. The crew of a hooked ship is told about it.

Done when:

- Hooking a rock at full speed turns the ship 90 degrees in under 10 seconds.
- Hooking a moving ship pulls both, by their weight.
- Cutting or letting go leaves the ship with the speed it had.

### P15 Riding the line

- **Owner:** Claude
- **Needs:** P10, P14
- **Folder:** `game/ride/`
- **Read:** The grappling hook

Build:

- Clip on, swing across to an island or an enemy deck, and let go. A comfort setting keeps the horizon steady.

Done when:

- You keep your momentum when you let go and when the line is cut.
- Letting go early, on time and late lands in three different places at least 3 m apart.
- Landing on a moving deck works at a 12 m/s difference in speed.

### P16 Falling and the rescue flare

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/flare/`
- **Read:** The grappling hook

Build:

- `class_name Rescue extends RefCounted`: where one sailor is, out of aboard, ashore, falling and dead, and what each event does. Events: fell, fired a flare, touched lava, ship sank, landed.
- `fire(at: Vector3, carrying: bool)` says where the sailor goes and whether treasure drops, and where.

Done when:

- A flare brings you back aboard, even in mid-air.
- Treasure you were carrying drops where you fired.
- If your ship sank meanwhile, you return to its replacement.
- Lava kills you, and you come back aboard.
- A flare fired while aboard does nothing and isn't used up.

### P17 Hook course

- **Owner:** Grok
- **Needs:** P14
- **Folder:** `game/hook_course/`
- **Read:** Tests to run in each stage, Open questions

Build:

- One course, played three times, with the hook reaching 45, 65 and 140 m: a turn around a rock, boarding a moving ship, and a missed approach.
- `play/hook_course.tscn` with a button for each reach, and a screen that compares your three runs.

Done when:

- A recorded captain tries every part at every reach. The note has the table, and says which parts can't be done at which reach.
- The owner can finish the 140 m run on a phone.

### P18 Rope, hook and their sounds

- **Owner:** ChatGPT
- **Needs:** P14
- **Folder:** `game/rope/`
- **Read:** The grappling hook

Build:

- The rope, slack and tight, the hook's flight, sparks where it bites, and the fray when it's cut.
- Sounds for firing, biting, straining and snapping, and the knock that a hooked crew hears through their hull.

Done when:

- A picture shows slack and tight side by side, and they look different from 60 m.
- The knock can be heard over full wind and a firing cannon.

### D1 How far should the hook reach?

- **Owner:** James
- **Needs:** P17

Play the hook course at 45, 65 and 140 m, then pick one. Islands get placed to suit the answer, so none are built before it.

### D4 Is first-person swinging comfortable?

- **Owner:** James
- **Needs:** P15

Swing five times in a row. If it makes you queasy, say when.

## Stage 3: The fight

What it must show: an attack from above, an escape below and one sale.

### P19 Cannon maths

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/shot/`
- **Read:** Ship combat, What the simulations show

Build:

- `class_name Shot`, all static functions. `at(from: Vector3, velocity: Vector3, seconds: float) -> Vector3` under `cannon.gravity`. `reaches(from: Vector3, to: Vector3) -> bool` within `cannon.range`, in a straight line.
- `aim(from: Vector3, to: Vector3) -> Vector3`: the starting velocity at `cannon.speed` that hits a still target, or zero if none does. Pick the flatter arc.
- `can_aim(side: int, bearing: float, pitch: float) -> bool`: `cannon.side_arc` degrees each way from straight out, up to `cannon.aim_up` above level and `cannon.aim_down` below it. Side is -1 for left and 1 for right.

Done when:

- At 10 degrees up, a shot rises 6.5 m within 0.1 m.
- A target 120 m away is in reach and one 121 m away isn't, at any height.
- For 1,000 random targets in reach, `aim` passes within 0.5 m of the target.
- Nothing within 30 degrees of the bow or stern can be aimed at.

### P20 Cannons on deck

- **Owner:** Claude
- **Needs:** P10, P19, P26, P30
- **Folder:** `game/cannon/`
- **Read:** Ship combat

Build:

- One on each side. Fetch a ball, load it, aim and fire, all by hand, on a deck that moves.
- Hits become a `HitReport` and open a breach.

Done when:

- Every shot needs its own ball, carried from the barrel.
- A shot takes the ship's own speed with it.
- From 50 m above and beside a still ship, 8 of 10 shots aimed at it hit.

### P21 Captains

- **Owner:** ChatGPT
- **Needs:** P01, P04, P19
- **Folder:** `game/captain/`
- **Read:** Ship combat, What the simulations show

Build:

- A captain who flies any ship through `ShipInput` alone, the same way a person does. It has no other way to move it.
- It gets above its rival, brings a side to bear, runs when it's losing and knows when it has got away. Three levels of skill.

Done when:

- Over 200 fights from level, the best level beats the worst at least 65% of the time.
- It never flies into lava or an island in 100 simulated minutes.
- One decision takes under 0.2 ms, so ten can run on a phone.

### P22 Fighters

- **Owner:** ChatGPT
- **Needs:** P10
- **Folder:** `game/fighters/`
- **Read:** Ship combat

Build:

- Enemy sailors with a pistol and a cutlass, on decks and on islands. They patrol, notice you, chase and give up.
- `play/fighters.tscn`: a courtyard with three.

Done when:

- A patrol notices someone in plain view within 2 seconds and never sees through a wall.
- They work on a moving deck without sliding off.

### P23 Pistol and cutlass

- **Owner:** Claude
- **Needs:** P10, P14
- **Folder:** `game/weapons/`
- **Read:** Ship combat, The grappling hook

Build:

- The player's own, by touch and by mouse. The cutlass cuts a hooked line.

Done when:

- Neither opens a breach, however many times it hits the hull.
- Cutting a line takes one swing and frees both ships.

### P24 The bell job

- **Owner:** ChatGPT
- **Needs:** P22, P25, P26
- **Folder:** `game/jobs_bell/`
- **Read:** Competition demo, Handcrafted world, The core loop, Tests to run in each stage

Build:

- A castle with a patrol, a bell clapper to carry off, and somebody to sell it to for `jobs.mesosphere`.
- `play/bell_job.tscn`: the castle below the buyer, close together with a low escape arch. Keep the opening and hook point adjustable until D1. Reuse this layout in P28.

Done when:

- The clapper can be put down to use a station and picked up again.
- It can be stolen without being seen, and also by fighting.
- Selling it pays once.

### P25 Jobs and pay

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/jobs/`
- **Read:** The core loop

Build:

- `class_name Job extends Resource`: zone, title, what to bring, pay, and what it can be traded for. `class_name JobBoard extends RefCounted` with `offer(zone: String, rng: RandomNumberGenerator) -> Job` and `deliver(job: Job, place: String) -> Dictionary`.
- The GDD's four jobs, and five more for each zone at the same pay, in one data file.

Done when:

- The bell pays 100, the idol 220 and the crucible 450. The lens gives a trophy and a chart instead of gold.
- The crucible gives 450 gold in a cloud city or a space kit at a surface foundry, never both.
- Whoever delivers it gets paid, once, whoever took the job.
- The same seed always offers the same jobs.

### P26 Carrying

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/carry/`
- **Read:** The core loop, The ship

Build:

- `class_name Hands extends RefCounted`: one thing at a time, out of cannonball, fuel can, plank and treasure. `take(thing: String) -> bool`, `put_down() -> String`, `use(on: String) -> bool`.
- `class_name Barrel extends RefCounted`: how many it holds, and taking one or putting one back.

Done when:

- Full hands can't take anything, or work a station.
- A ball only loads a cannon, a can only feeds the boiler, and a plank only patches a breach. Anything else is refused and stays in hand.
- Nothing appears or vanishes over 10,000 random moves between hands, barrels and deck.

### P27 Weapon sounds

- **Owner:** ChatGPT
- **Needs:** nothing
- **Folder:** `game/audio/weapons/`
- **Read:** Ship combat, Damage and sinking

Build:

- Cannon from the deck and from far off, ball on wood, breach, pistol, cutlass, and the last groan of a ship going down.
- `class_name WeaponSounds`, one function for each, and `play/weapon_sounds.tscn`.

Done when:

- A cannon 100 m away sounds clearly different from one on your own deck.
- No peak goes above -1 dB. Everything together is under 2 MB. `credits.md` says how each was made.

### P28 The first fight

- **Owner:** Claude
- **Needs:** P20, P21, P23, P24
- **Folder:** `game/fight/`
- **Read:** Competition demo, Tests to run in each stage

Build:

- `play/first_fight.tscn`: take the clapper, come home under fire from one enemy sloop, and sell it.

Done when:

- It can be won by attacking from above and by escaping below, and a recorded run shows each.
- Both runs start from the same setup. The low arch gives cover and a reachable hook point. A loss and retry reset the ship, rope, rival, cargo and payment without a page reload.
- The owner has played it.

### P29 Fight simulation

- **Owner:** Grok
- **Needs:** P19, P21, P30
- **Folder:** `sims/fights/`
- **Read:** What the simulations show

Build:

- 1,000 fights for each row of the GDD's table, using the game's own ship, shots, pressure and captains. Vary each starting value by up to 15%, stop after 15 minutes, and print the same five columns.
- `tools/sim.sh fights 1000`.

Done when:

- The same seed gives the same table twice.
- The note puts the new table beside the GDD's. Wherever a column differs by more than 100 fights, it says why.
- All of it runs in under 10 minutes.

### D2 Can a solo captain manage the walk between stations?

- **Owner:** James
- **Needs:** P28

Play the first fight alone, twice. If you were ever running back and forth without enjoying it, say between which stations.

## Stage 4: Survival

What it must show: a repair that saves the ship, and a loss that leaves only loot.

### P30 Pressure and breaches

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/hull/`
- **Read:** Damage and sinking

Build:

- `class_name Hull extends RefCounted`: `pressure`, `breaches`, `sunk`. `step(dt: float, pumping: bool)`, `hit(added: float, new_breaches: int)`, and `patch(dt: float) -> bool`, which is true on the tick a patch is finished, when the caller takes a plank.
- Signals `warned`, once each time the pressure passes `hull.warning`, and `went_down`, once.

Done when:

- One breach sinks an untouched ship in 50 seconds, within a tick.
- With one breach and the pump going, pressure falls by 6 a second, and never goes below zero.
- A patch takes 5 seconds. Stopping halfway starts it over.
- Reaching 100 on the same tick that a patch finishes still sinks the ship.
- Nothing changes after it has sunk.

### P31 Pump and patch

- **Owner:** Claude
- **Needs:** P10, P26, P30
- **Folder:** `game/repair/`
- **Read:** Damage and sinking

Build:

- The hand pump, and patching a breach you can see with a plank you carried there. Steam shows where each breach is.

Done when:

- One person can't pump and patch at once.
- A breach is always somewhere a person can reach.
- `play/repair.tscn` starts with three breaches, and it can be saved.

### P32 Hot ram rules

- **Owner:** Grok
- **Needs:** P30
- **Folder:** `game/ram/`
- **Read:** Hot ram

Build:

- `class_name HotRam extends RefCounted`: `glowing(fallen: float) -> bool` past `ram.hot_after`, `shrieking(power_cut: bool) -> bool` from the first moment of the drop, and `strike(above: Hull, below: Hull, fallen: float, pair: String, touching: bool)`.

Done when:

- A hit after a 69 m fall isn't hot. After 71 m it is.
- A hot hit gives the ship below 60 pressure and three breaches and the diver one breach. It counts once, even if the hulls touch for 5 seconds, and again after they part.
- Alone on an untouched ship, pumping first and then patching saves it. Patching all three without pumping sinks it.
- With one breach already open for a second, no order of work by one person saves it. One pumping while another patches does.
- At 40 pressure the hit sinks the ship at once.

### P33 The hot ram, for real

- **Owner:** Claude
- **Needs:** P11, P31, P32
- **Folder:** `game/diving/`
- **Read:** Hot ram

Build:

- Cut the power above somebody and hit them. The keel glows, the vent shrieks, and the crew below has time to turn.
- `play/hot_ram.tscn`, from above and from below.

Done when:

- A recorded crew that turns 1 second after the shriek gets away.
- Only a direct downward hit counts. A glancing one is a bump.
- Falling past and restoring power at the whistle saves the diver.

### P34 Wrecks and loot

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/wreck/`
- **Read:** Sunk ships

Build:

- `class_name Wreck extends RefCounted`: made from a sunk ship's cargo, supplies and fitted upgrades. `step(dt: float)`, `take(item: String) -> bool`, `lava_at(height: float)`, and signals for the pocket failing and for each thing lava destroys.

Done when:

- The wreck floats for 60 seconds, within a tick, and then its loose cargo falls.
- Treasure and supplies can be taken. Fitted upgrades are gone from the start.
- A ship lost in lava leaves nothing.
- Nothing can be done to save the ship.

### P35 Sinking and salvage

- **Owner:** Claude
- **Needs:** P31, P34
- **Folder:** `game/sinking/`
- **Read:** Sunk ships

Build:

- A ship at 100 pressure breaks, hangs weightless and can be boarded and looted. Its crew returns on a new ship.

Done when:

- Two ships can loot the same wreck.
- When the pocket fails, what's left falls, and lava destroys it.
- `play/salvage.tscn`, and the owner has played it.

### P36 Steam, breaches and the glowing keel

- **Owner:** ChatGPT
- **Needs:** P05, P30, P32
- **Folder:** `game/steam/`
- **Read:** Hot ram, Damage and sinking

Build:

- Steam from each breach, pressure you can see in the hull, the keel going from dull red to white, and the wreck's weightless pocket.

Done when:

- A picture shows 0, 1 and 3 breaches, and they can be told apart from 100 m.
- The keel turns white at 70 m of fall and not before.
- All of it together stays under 10 draw calls a ship.

### P37 Hot ram simulation

- **Owner:** Grok
- **Needs:** P01, P04, P32
- **Folder:** `sims/ram/`
- **Read:** Hot ram

Build:

- 4,000 drops for each reaction time of 1, 1.5, 2, 2.5 and 3 seconds, using the game's own ship. The ship below turns when its crew reacts. Print the share that got away.

Done when:

- The same seed gives the same table twice.
- The GDD says 97% get away at 1 second and 26% at 3. The note gives the new numbers and explains any gap of more than 10 points.

### P38 Repair simulation

- **Owner:** Grok
- **Needs:** P30, P32
- **Folder:** `sims/repair/`
- **Read:** Damage and sinking

Build:

- For crews of one and two, 0 to 4 breaches and 0 to 60 pressure in steps of 5: can the ship be saved, by the best order of work, and how long does it take?

Done when:

- It agrees with every line about the hot ram in the GDD.
- The note has one table for each crew size, and says where one more breach turns a sure save into a sure loss.

## Stage 5: The world

What it must show: a full trip from the surface to space.

### P39 The height of the world

- **Owner:** Claude
- **Needs:** P01, P02
- **Folder:** `game/world/`
- **Read:** The world, Map size

Build:

- Where each zone sits, how wind and gravity change with height, the wrap at the edges, and moving the world around the player so nothing shakes far from the middle.

Done when:

- Flying off the east edge brings you to the west with nothing visible happening.
- At the farthest corner, a still object moves less than 1 mm on screen in a minute.
- The note has the height of each zone and how long the climb from lava to space takes. There's no hard divider anywhere.

### P40 Zones

- **Owner:** Grok
- **Needs:** P39
- **Folder:** `game/zones/`
- **Read:** The world, The core loop

Build:

- `class_name Zones`, all static functions: which zone a height is in, how far into the next one it has blended, and what each zone holds: places, hazards, order and pay.

Done when:

- Every height from the lava to the edge of space has a zone, and the blend never jumps by more than 1% for each meter.
- The order is mesosphere, troposphere, surface, space.

### P41 The island kit

- **Owner:** Claude
- **Needs:** P05, P11, D1
- **Folder:** `game/islands/kit/` and `tools/islands/`
- **Read:** Island counts, The grappling hook

Build:

- An `IslandPlan` that lists pieces and where they go, and the builder that turns one into an island.
- `tools/islands/check.sh`: every island has a place to land, two or more holds within the hook's reach, loot that can be reached on foot, and stays inside the phone's budget.
- One finished island for each zone, to copy from.

Done when:

- The same plan always builds the same island.
- The checker fails an island with no landing place, one with nothing to hook, and one that costs too much to draw.
- The note tells Grok how to write a plan, with an example.

### P42 The chart table

- **Owner:** Grok
- **Needs:** P02
- **Folder:** `game/chart_table/`
- **Read:** Map size

Build:

- A chart you look down at: your ship, places you've found, and a pin you can set. For the pin it shows the nearest copy, its bearing, the height difference and the time to climb.
- `play/chart_table.tscn` with 20 made-up places.

Done when:

- A pin across the edge points the short way.
- Places that aren't found yet don't show.
- It can be read on a phone held sideways, in a picture at 844 by 390.

### P43 Storms

- **Owner:** ChatGPT
- **Needs:** P07
- **Folder:** `game/storm/`
- **Read:** The world, Between islands

Build:

- Rain that hides ships, and lightning that shows a sail for a moment. It drifts across the map.
- `Storm.hides(from: Vector3, to: Vector3) -> bool` and `play/storm.tscn`.

Done when:

- A ship 80 m away in the rain can't be seen in a picture, and can during a flash.
- Thunder comes later the farther away the lightning is.

### P44 What turns up between islands

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/encounters/`
- **Read:** Between islands

Build:

- `class_name Encounters extends RefCounted`: `step(dt: float, on_route: bool) -> String` names what turns up next, out of sky whale, merchant ship, drifting wreck, storm and meteor shower. Some stretches are marked empty on purpose.

Done when:

- On a route, the gap is always between 45 and 90 seconds. In a stretch marked empty, nothing comes.
- Over 1,000 in a row, the same thing never comes three times running, and each makes up at least 10%.
- With all ten ships taken by players, merchants stop and there are more wrecks and whales.
- The same seed gives the same list.

### P45 Sky whale

- **Owner:** ChatGPT
- **Needs:** P14
- **Folder:** `game/whale/`
- **Read:** Between islands

Build:

- It drifts, can be hooked for a tow or a swing, and may dive and take you with it.

Done when:

- A hooked whale tows the sloop at 8 m/s or more.
- Before it dives it does something a crew can learn to notice, at least 3 seconds ahead.

### P46 Merchant ships and escorts

- **Owner:** ChatGPT
- **Needs:** P21
- **Folder:** `game/merchant/`
- **Read:** Between islands

Build:

- A slow ship with cargo that sails to a dock, and an escort that turns on whoever attacks it.
- `play/merchant.tscn`.

Done when:

- Following it leads to a dock. Robbing it brings the escort within 10 seconds.
- An escort leaves a ship alone that only passes by.

### P47 Drifting wrecks

- **Owner:** Grok
- **Needs:** P26, P34
- **Folder:** `game/drifting/`
- **Read:** Between islands

Build:

- Wrecks found between islands, with spare planks or a better hook spool. `roll(rng: RandomNumberGenerator) -> Wreck`.

Done when:

- Every wreck holds something worth leaving the helm for.
- A hook spool turns up in 1 of 8, within 2 points over 10,000 rolls.

### P48 Meteor showers

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/meteors/`
- **Read:** Between islands, The world

Build:

- `class_name MeteorShower`: where and when each one falls, a glowing trail, and metal to salvage from a fresh impact. `play/meteors.tscn`.

Done when:

- Every landing spot glows for at least 2 seconds first.
- The trail can be seen from 1 km away in a picture.
- The same seed gives the same shower.

### P49 Ten ships

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/roster/`
- **Read:** Between islands

Build:

- `class_name Roster extends RefCounted`: ten places, held by players, merchants, escorts and other computer-controlled ships. `join()`, `leave(ship: int)`, and `step(seen: Array[int], fighting: Array[int])`.

Done when:

- There are never more than ten and never fewer, over 10,000 random joins and leaves.
- Merchants and escorts count toward the ten.
- A joining player replaces a computer-controlled ship only when it's out of sight and out of combat. Until then they wait.
- With ten players there are no merchants.

### P50 The small world

- **Owner:** Claude
- **Needs:** P21, P39, P49, P89, P90, P91, P92, P93, P94, P95, P96
- **Folder:** `game/small_world/`
- **Read:** Build plan, Between islands

Build:

- The first 16 places on a small map that wraps, with ten ships in it.

Done when:

- It runs at 30 frames a second or more on the owner's iPhone.
- The owner has flown from one place to another in every zone.

### P51 Upgrades

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/upgrades/`
- **Read:** The core loop, The grappling hook

Build:

- `class_name Upgrades extends RefCounted`: what each one changes, by name of the number in `tune.json`, and what's fitted now. At least a hook spool, a second fuel rack, a stronger pump and a tougher sail.

Done when:

- Fitting one changes its number for that ship only. Losing it puts the number back.
- They're all lost when the ship sinks and when you log off.
- No upgrade is owned at the start.

### P52 The foundry and the space kit

- **Owner:** ChatGPT
- **Needs:** P14, P25, P51
- **Folder:** `game/foundry/`
- **Read:** Space, The core loop

Build:

- A surface foundry that trades a crucible for a space kit, and the kit itself: an anchor winch with two anchors, in place of one cannon.

Done when:

- The second anchor can catch before the first lets go. If it misses, the first still holds.
- A kit that isn't fitted can be stolen and used.
- Fitting it removes a cannon. It's lost with the ship.

### P53 Space

- **Owner:** Claude
- **Needs:** P14, P39
- **Folder:** `game/space/`
- **Read:** Space

Build:

- Gravity pulls outward, the wind is weak and a ship keeps drifting the way it was going. It stays upright.
- `play/space.tscn`: satellites, a mini-moon and a way back.

Done when:

- With two anchors a recorded captain goes in and comes back. With the ordinary hook it goes in and fails to come back in at least 7 of 10 tries.
- Drifting too far loses the ship, and the crew gets a new one.

### P54 The temple job

- **Owner:** ChatGPT
- **Needs:** P24, P43
- **Folder:** `game/jobs_temple/`
- **Read:** The core loop

Build:

- Open a sluice in a storm and take the idol, for `jobs.troposphere`.

Done when:

- The way in can be worked out by looking, without text.
- It can be finished alone and by two.

### P55 The crucible job

- **Owner:** ChatGPT
- **Needs:** P08, P24
- **Folder:** `game/jobs_crucible/`
- **Read:** The core loop

Build:

- Lift a crucible out between jets of magma, for `jobs.surface` or a space kit.

Done when:

- The jets follow a rhythm a person can learn in three tries.
- The crucible slows whoever carries it.

### P56 The observatory job

- **Owner:** ChatGPT
- **Needs:** P24, P53
- **Folder:** `game/jobs_observatory/`
- **Read:** The core loop, Space

Build:

- Swing behind a satellite and load an observatory lens, for a trophy and a chart.

Done when:

- It can't be reached in a straight line.
- The chart shows one place that wasn't on it before.

### P57 Fortresses

- **Owner:** ChatGPT
- **Needs:** P20, P41
- **Folder:** `game/fortress/`
- **Read:** Island counts

Build:

- Gun batteries that guard a vault. They can be avoided, silenced or out-climbed.

Done when:

- The batteries obey the same range and aim as a ship's cannon.
- There's at least one way in that no battery covers.

### P58 Leaving the game

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/leaving/`
- **Read:** Leaving the game

Build:

- `class_name Leaving extends RefCounted`: what happens to a ship when a sailor's connection drops, when they come back, and when they choose to quit.

Done when:

- A dropped solo ship stays for 10 minutes with its cargo and upgrades, and can be attacked and rejoined.
- When the last one aboard quits, the ship sinks, its loose cargo stays, and there's no rejoining.
- If one of two quits, nothing happens to the ship.

### P59 Gold a minute

- **Owner:** Grok
- **Needs:** P25, P39
- **Folder:** `sims/gold/`
- **Read:** Tests to run in each stage, The core loop

Build:

- For each zone: how long a trip takes at real speeds, how often it fails, and the gold it earns a minute, failed trips included. Try failure rates from 0% to 60%.

Done when:

- The note says at what failure rate each zone stops being worth it, and whether going lower pays more.

### P60 Two ways up

- **Owner:** Grok
- **Needs:** P41
- **Folder:** `sims/climbs/`
- **Read:** The core loop, Tests to run in each stage

Build:

- One stretch with two covered climbs. Put a watcher at 1,000 spots and see how often it can cover both within cannon range.

Done when:

- The note says how far apart the climbs must be before one ship can't watch both.

### P61 The full trip

- **Owner:** Claude
- **Needs:** P33, P35, P50, P52, P53, P55
- **Folder:** `game/full_trip/`
- **Read:** Build plan

Build:

- Start on the surface, earn a space kit, climb through every zone and reach space, with other ships about.

Done when:

- A recorded captain does it start to finish.
- The owner has done it.

### D3 Does the sky feel empty between islands?

- **Owner:** James
- **Needs:** P50

Fly the small world for 15 minutes. If you got bored, say where. The full map gets built to suit the answer.

## Any time

These don't belong to one stage.

### P62 Saved games

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/save/`
- **Read:** The core loop

Build:

- `class_name SaveFile extends RefCounted`: banked gold, cosmetics and discoveries, in `user://`. Write to a second file first, then swap.

Done when:

- Only those three things are kept. Upgrades and cargo never are.
- A damaged or half-written file is set aside, and the last good one is used.
- A file from an older version still opens.

### P63 Settings

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/settings/`
- **Read:** Build plan

Build:

- `play/settings.tscn` and what it remembers: volume for sounds and music, look speed, tilt with the ship, steady horizon on the line, text size and left-handed touch.

Done when:

- Every setting is still there after a restart.
- It works by touch alone and by keyboard alone.
- It fits a phone held sideways, in a picture at 844 by 390, at the largest text size too.

### P64 Dials

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/dials/`
- **Read:** The ship, Damage and sinking

Build:

- Faces drawn in script that a station can show: height with its zone, speed, compass, wind, fuel and pressure with a mark at 75. `play/dials.tscn` moves them all.

Done when:

- Each needle is within 1 degree of where it should be at empty, half and full.
- The compass turns the short way past north.
- All six can be read in a picture 300 pixels wide each.

### P65 The log book

- **Owner:** Grok
- **Needs:** P62
- **Folder:** `game/logbook/`
- **Read:** The core loop

Build:

- What you've found, sold and lost, as a book you can page through. `play/logbook.tscn`.

Done when:

- It keeps the last 200 entries, newest first.
- Long names don't run off the page at the largest text size.

### P66 Supplies

- **Owner:** Grok
- **Needs:** P26
- **Folder:** `game/supplies/`
- **Read:** The ship, Between islands

Build:

- How many balls, planks and fuel cans a sloop starts with and can hold, and restocking at an outpost. In doubt, do what Sea of Thieves does, and say in the note what that was.

Done when:

- A new ship can fight, patch and boost at least three times each.
- Nothing can be stocked past its limit.

### P67 Names

- **Owner:** Grok
- **Needs:** nothing
- **Folder:** `game/names/`
- **Read:** Island counts

Build:

- Names for 160 places, 60 ships and 60 captains, in a data file, sorted by zone. Plain words that say something about the place.

Done when:

- No name is used twice or runs past 22 letters.
- None comes from Sea of Thieves or another game.
- Names in different zones feel different. The note gives five of each.

### P68 Music

- **Owner:** ChatGPT
- **Needs:** nothing
- **Folder:** `game/audio/music/`
- **Read:** The world

Build:

- One theme, arranged for each zone, plus a fight and a sinking. It changes as you climb without stopping. `play/music.tscn` with a height slider.

Done when:

- Moving between two zones never has a gap or a clash.
- Loops join without a click. Everything together is under 8 MB. `credits.md` says how it was made.

### P69 World sounds

- **Owner:** ChatGPT
- **Needs:** nothing
- **Folder:** `game/audio/world/`
- **Read:** The world, Between islands

Build:

- The magma's rumble, rain, thunder, waterfalls, a cloud city at a distance, the whale, and the near-silence of space.
- `class_name WorldSounds`, and `play/world_sounds.tscn`.

Done when:

- With eyes closed, each zone can be told from the others.
- No peak goes above -1 dB. Everything together is under 5 MB. `credits.md` says how each was made.

### P70 Wind over the map

- **Owner:** Grok
- **Needs:** P01, P02
- **Folder:** `game/weather/`
- **Read:** The ship, Space

Build:

- The real `Wind`: it changes smoothly with place, height and time, and weakens toward space.

Done when:

- Moving 10 m or waiting 1 second never turns it by more than 2 degrees.
- It matches across the map's edges.
- Averaged over an hour, no direction gets more than 40% of the time.

### P71 Phone budget

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/budget/`
- **Read:** Build plan

Build:

- `class_name Budget`: counts triangles, meshes, materials, lights and shadow casters in a scene. The test runs it on every scene in `game/*/play/`.

Done when:

- The limits are written in one place, with the reason for each.
- A scene made to break each limit fails.

## Pieces for islands

Three pieces to a task. Each is a script that builds a mesh with `LowPoly` in its zone's colors, plus a collision shape. Several versions come from one script and a seed. The samples from P05 are the standard.

### P73 Mesosphere pieces 1

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/mesosphere_1/`
- **Read:** The world

Build:

- Three pieces: a grassy slab, a cloud skirt and a cliff edge. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P74 Mesosphere pieces 2

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/mesosphere_2/`
- **Read:** The world

Build:

- Three pieces: a house, a market stall and a lamp post. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P75 Mesosphere pieces 3

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/mesosphere_3/`
- **Read:** The world

Build:

- Three pieces: a castle wall, a corner tower and a gate. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P76 Mesosphere pieces 4

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/mesosphere_4/`
- **Read:** The world

Build:

- Three pieces: a windmill, a bell tower and a footbridge. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P77 Troposphere pieces 1

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/troposphere_1/`
- **Read:** The world

Build:

- Three pieces: a jungle tree, a giant root and a clump of ferns. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P78 Troposphere pieces 2

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/troposphere_2/`
- **Read:** The world

Build:

- Three pieces: a waterfall, a pool and stepping stones. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P79 Troposphere pieces 3

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/troposphere_3/`
- **Read:** The world

Build:

- Three pieces: temple stairs, a column whole and broken, and an altar. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P80 Troposphere pieces 4

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/troposphere_4/`
- **Read:** The world

Build:

- Three pieces: a vine bridge, a stone head and a covered tunnel. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P81 Surface pieces 1

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/surface_1/`
- **Read:** The world

Build:

- Three pieces: a basalt spire, a column cluster and a crust shelf. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P82 Surface pieces 2

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/surface_2/`
- **Read:** The world

Build:

- Three pieces: a foundry shed, a chimney and a crane. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P83 Surface pieces 3

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/surface_3/`
- **Read:** The world

Build:

- Three pieces: a chain dock, a slag heap and a crucible stand. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P84 Surface pieces 4

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/surface_4/`
- **Read:** The world

Build:

- Three pieces: a magma vent, a cracked arch and a covered flue. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P85 Space pieces 1

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/space_1/`
- **Read:** The world

Build:

- Three pieces: space rocks, a mini-moon and a crater. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P86 Space pieces 2

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/space_2/`
- **Read:** The world

Build:

- Three pieces: a satellite body, a solar panel and a dish. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P87 Space pieces 3

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/space_3/`
- **Read:** The world

Build:

- Three pieces: a station corridor, a hatch and a broken ring. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

### P88 Space pieces 4

- **Owner:** Grok
- **Needs:** P05
- **Folder:** `game/pieces/space_4/`
- **Read:** The world

Build:

- Three pieces: an observatory dome, a telescope and an anchor post. `play/pieces.tscn` shows them side by side.

Done when:

- Each has one material, under 500 triangles and a collision shape that fits within 20 cm.
- Five seeds give five versions that all pass, and the same seed gives the same one.
- Solid pieces have at least one spot marked where a hook can hold.

## The first 16 places

For the small world. Two to a task, written as an `IslandPlan` from the pieces above.

### P89 First places: a large castle island and a small meadow

- **Owner:** Grok
- **Needs:** P41, P73, P74, P75, P76
- **Folder:** `game/islands/places/first_89/`
- **Read:** Island counts, The world

Build:

- Mesosphere: a large castle island and a small meadow.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P90 First places: a small village and a seapost

- **Owner:** Grok
- **Needs:** P41, P73, P74, P75, P76
- **Folder:** `game/islands/places/first_90/`
- **Read:** Island counts, The world

Build:

- Mesosphere: a small village and a seapost.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P91 First places: a large temple island and a small jungle rock

- **Owner:** Grok
- **Needs:** P41, P77, P78, P79, P80
- **Folder:** `game/islands/places/first_91/`
- **Read:** Island counts, The world

Build:

- Troposphere: a large temple island and a small jungle rock.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P92 First places: a small waterfall and a seapost

- **Owner:** Grok
- **Needs:** P41, P77, P78, P79, P80
- **Folder:** `game/islands/places/first_92/`
- **Read:** Island counts, The world

Build:

- Troposphere: a small waterfall and a seapost.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P93 First places: a large foundry island and a small spire

- **Owner:** Grok
- **Needs:** P41, P81, P82, P83, P84
- **Folder:** `game/islands/places/first_93/`
- **Read:** Island counts, The world

Build:

- Surface: a large foundry island and a small spire.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P94 First places: a small arch and a seapost

- **Owner:** Grok
- **Needs:** P41, P81, P82, P83, P84
- **Folder:** `game/islands/places/first_94/`
- **Read:** Island counts, The world

Build:

- Surface: a small arch and a seapost.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P95 First places: a large derelict station and a small moon

- **Owner:** Grok
- **Needs:** P41, P85, P86, P87, P88
- **Folder:** `game/islands/places/first_95/`
- **Read:** Island counts, The world

Build:

- Space: a large derelict station and a small moon.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

### P96 First places: a small satellite and a seapost

- **Owner:** Grok
- **Needs:** P41, P85, P86, P87, P88
- **Folder:** `game/islands/places/first_96/`
- **Read:** Island counts, The world

Build:

- Space: a small satellite and a seapost.

Done when:

- `tools/islands/check.sh` passes for both.
- A picture from 400 m and one from the ground show each.
- They don't look like each other or like the example.

## The full map

The rest of the 158 places and the two landmarks. These wait until the owner has flown the small world.

### P101 Mesosphere: large islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_1/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P102 Mesosphere: large islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_2/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P103 Mesosphere: large islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_3/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P104 Mesosphere: large islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_4/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P105 Mesosphere: large islands 5

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_5/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P106 Mesosphere: large islands 6

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_6/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P107 Mesosphere: large islands 7

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_large_7/`
- **Read:** Island counts, The world

Build:

- One large island, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P108 Mesosphere: small islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_small_1/`
- **Read:** Island counts, The world

Build:

- 5 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P109 Mesosphere: small islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_small_2/`
- **Read:** Island counts, The world

Build:

- 5 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P110 Mesosphere: small islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_small_3/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P111 Mesosphere: small islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_small_4/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P112 Mesosphere: seaposts

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_seaposts/`
- **Read:** Island counts, The world

Build:

- 3 seaposts, each with a buyer, supplies and room for one ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P113 Troposphere: large islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_1/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P114 Troposphere: large islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_2/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P115 Troposphere: large islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_3/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P116 Troposphere: large islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_4/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P117 Troposphere: large islands 5

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_5/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P118 Troposphere: large islands 6

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_6/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P119 Troposphere: large islands 7

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_large_7/`
- **Read:** Island counts, The world

Build:

- One large island, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P120 Troposphere: small islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_small_1/`
- **Read:** Island counts, The world

Build:

- 5 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P121 Troposphere: small islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_small_2/`
- **Read:** Island counts, The world

Build:

- 5 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P122 Troposphere: small islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_small_3/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P123 Troposphere: small islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_small_4/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P124 Troposphere: seaposts

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/troposphere_seaposts/`
- **Read:** Island counts, The world

Build:

- 3 seaposts, each with a buyer, supplies and room for one ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P125 Surface: large islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_large_1/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P126 Surface: large islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_large_2/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P127 Surface: large islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_large_3/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P128 Surface: large islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_large_4/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P129 Surface: large islands 5

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_large_5/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P130 Surface: large islands 6

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_large_6/`
- **Read:** Island counts, The world

Build:

- One large island, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P131 Surface: small islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_small_1/`
- **Read:** Island counts, The world

Build:

- 5 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P132 Surface: small islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_small_2/`
- **Read:** Island counts, The world

Build:

- 5 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P133 Surface: small islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_small_3/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P134 Surface: small islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_small_4/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P135 Surface: seaposts

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/surface_seaposts/`
- **Read:** Island counts, The world

Build:

- 3 seaposts, each with a buyer, supplies and room for one ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P136 Space: large islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_large_1/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P137 Space: large islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_large_2/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P138 Space: large islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_large_3/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P139 Space: large islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_large_4/`
- **Read:** Island counts, The world

Build:

- Two large islands, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P140 Space: large islands 5

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_large_5/`
- **Read:** Island counts, The world

Build:

- One large island, each with a landmark you can steer by, two ways ashore and somewhere to hide a ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P141 Space: small islands 1

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_small_1/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P142 Space: small islands 2

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_small_2/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P143 Space: small islands 3

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_small_3/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P144 Space: small islands 4

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_small_4/`
- **Read:** Island counts, The world

Build:

- 4 small islands. Each has one idea a player would remember.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P145 Space: seaposts

- **Owner:** Grok
- **Needs:** P50, D1, D3
- **Folder:** `game/islands/places/space_seaposts/`
- **Read:** Island counts, The world

Build:

- 3 seaposts, each with a buyer, supplies and room for one ship.

Done when:

- `tools/islands/check.sh` passes for each.
- A picture from 400 m shows them side by side, and each has its own outline.
- None repeats a layout already in `game/islands/places/`.

### P151 Mesosphere: outpost 1 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_outpost_1/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P152 Mesosphere: outpost 2 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_outpost_2/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P153 Mesosphere: outpost 3 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_outpost_3/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P154 Mesosphere: outpost 4 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/mesosphere_outpost_4/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P155 Troposphere: outpost 1 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/troposphere_outpost_1/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P156 Troposphere: outpost 2 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/troposphere_outpost_2/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P157 Troposphere: outpost 3 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/troposphere_outpost_3/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P158 Troposphere: outpost 4 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/troposphere_outpost_4/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P159 Surface: outpost 1 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/surface_outpost_1/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P160 Surface: outpost 2 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/surface_outpost_2/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P161 Surface: outpost 3 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/surface_outpost_3/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P162 Surface: outpost 4 of 4

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/surface_outpost_4/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P163 Space: outpost 1 of 2

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/space_outpost_1/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P164 Space: outpost 2 of 2

- **Owner:** ChatGPT
- **Needs:** P41, P50, D1, D3
- **Folder:** `game/islands/places/space_outpost_2/`
- **Read:** Island counts, The world

Build:

- One outpost, designed by hand: docks for four ships, a job board, somebody who buys treasure, supplies, and a skyline of its own.

Done when:

- `tools/islands/check.sh` passes.
- It can be told from the zone's other outposts by its outline alone, in pictures from 600 m.
- Everything a crew needs is under a minute's walk from the dock.

### P171 The caldera

- **Owner:** Claude
- **Needs:** P41, P50, P57, D1, D3
- **Folder:** `game/islands/places/caldera/`
- **Read:** Island counts, The world

Build:

- The surface landmark: a massive crater with a fortress, a foundry and a vault in reach of the lava.

Done when:

- It can be seen and recognised from 2 km away.
- Two crews can be on it at once and not find each other straight away.
- It stays inside the phone's budget.

### P172 The orbital observatory

- **Owner:** Claude
- **Needs:** P41, P50, P57, D1, D3
- **Folder:** `game/islands/places/orbital_observatory/`
- **Read:** Island counts, The world

Build:

- The space landmark: a huge station that can be seen from the top of the mesosphere.

Done when:

- It can be seen and recognised from 2 km away.
- Two crews can be on it at once and not find each other straight away.
- It stays inside the phone's budget.
