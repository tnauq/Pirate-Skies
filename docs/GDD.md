# Pirate Skies game design document

Copied from the design doc on December 31, 2026. Change it here from now on.

Pirate Skies is a first-person steampunk piracy game inspired by Sea of Thieves. You work an airship by hand, swing on its grappling hook and steal treasure from rivals. The higher ship has the advantage in a fight, and the richest ordinary treasure lies lowest.

**Default rule:** when a mechanic or decision is in doubt, do what Sea of Thieves does.

**How to read the numbers:** speeds, ranges, prices and times marked “starting value” are proposals to test. Everything else is agreed or a merged design choice.

## Competition demo

**February 1, 2027** is the target for one replayable solo bell theft in the Mesosphere. This scope takes priority over the full-game plans below. See the [production priorities and playtest dates](DEMO.md).

Fly one hand-operated sloop to the castle, steal the clapper and sell it at the high trading post. One rival contests the return. Hold height and fight, or dive through the low arch using the bow hook for a tight turn. Both choices happen at the helm in the same fixed space. The castle, arch and buyer are the only three playable landmarks. Distant scenery supports navigation.

Demonstrate both wins, a loss and a clean retry. Test touch controls throughout on iPhone 17e Safari. Keep one complete run playable before adding detail. Additional jobs, zones, fleets and the wider map can wait.

## The core loop

1. Take a job or follow a landmark.
2. Dive for treasure, which gets richer the lower you go.
3. Load it by hand and decide whether to risk another stop.
4. Haul it back up through contested sky. Whoever delivers it gets paid.

The cloud cities pay the most for treasure from the surface. The crew that dived for it has given up its height and must climb home past everyone else. At least two covered routes lead up, so one crew can’t block the trade.

| Zone | Example job | Starting value |
| --- | --- | --- |
| Mesosphere | Steal a bell clapper past a castle patrol | 100 gold |
| Troposphere | Open a sluice in a storm and take the temple idol | 220 gold |
| Surface | Lift a crucible out between jets of magma | 450 gold in a cloud city, or a space kit if traded at a surface foundry |
| Space interface | Swing behind a satellite to load an observatory lens | A rare trophy and a chart |

**What you keep:** gold you have banked, cosmetics and discoveries. Upgrades are found in the world and bolted to the ship. They are lost when it sinks or you log off, so no one starts with a stronger ship.

## The world

The world has four zones, listed from top to bottom.

| Zone | Look and places | Hazards | Voyage order |
| --- | --- | --- | --- |
| Space interface | Satellites, mini-moons, perhaps a derelict station | Weak wind and an outward pull into nothingness | 4th |
| Mesosphere | Cloud cities, castles and grassy plains | Meteors and comets | 1st |
| Troposphere | Dense jungle, waterfalls off the edges, overgrown temples | Storms that hide ships until lightning shows them | 2nd |
| Surface | Lava with basalt spires | Magma plumes, with a rumble and sparks as warning | 3rd |

There is no hard divider between zones. As in Sea of Thieves, a zone only sets how difficult its attractions are, and anyone can dive on day one. The only upper limit is drifting off into space.

The look is stylized like Breath of the Wild, with simple graphics. Distant sails, ropes, muzzle smoke and magma warnings matter more than decoration.

### Map size

- Corner to corner takes most ships 30 to 45 minutes in a straight line.
- The map wraps east to west and north to south. Height never wraps.
- Because of the wrap, the farthest place by the shortest route is only half that trip away.
- The chart shows the nearest copy of a destination, with its bearing, height difference and time to climb.

### Island counts

These are long-term world targets. The counts are double those in Sea of Thieves, because the world has a third dimension.

| Zone | Based on | Outposts | Seaposts | Large islands | Small islands | Total |
| --- | --- | --- | --- | --- | --- | --- |
| Mesosphere | Shores of Plenty | 4 | 4 | 14 | 20 | 42 |
| Troposphere | Ancient Isles | 4 | 4 | 14 | 20 | 42 |
| Surface | The Wilds | 4 | 4 | 12 | 20 | 40 |
| Space interface | Devil’s Roar | 2 | 4 | 10 | 18 | 34 |
| **Total** |  | **14** | **16** | **50** | **78** | **158** |

Two massive landmarks bring the total to 160, such as a surface caldera and an orbital observatory. Space has the fewest places because it is the endgame zone and is much thinner from top to bottom. The base counts come from the [Sea of Thieves wiki](https://seaofthieves.wiki.gg/wiki/Locations).

These places come on top of the island counts:

- **Fortresses:** their gun batteries guard vaults.
- **Hanging shrines and treasuries:** a rising plume of glowing mist marks each one beneath a rock shelf.
- **Uncharted places:** reefs, hidden docks and black-market buyers stay off the chart until found.

### Handcrafted world

The map must feel handcrafted. Use Sea of Thieves as the reference for how players learn places by sight. Give each island a purpose, a recognizable silhouette, a history visible in the terrain and an individually composed approach. Design the underside for players flying below. Shape the gaps between islands as carefully as the islands themselves.

Reusable pieces and weighted variations are development tools. Curate alternatives, refine the chosen layout by hand and save it. Keep geography fixed across sessions. Reject repeated layouts, evenly scattered props and interchangeable landmarks. A player should be able to give directions from memory.

### Between islands

Something worth steering toward should come up every 45 to 90 seconds on ordinary routes (starting value). Some stretches stay empty on purpose, for scale.

| What you see | Why turn toward it | What it risks |
| --- | --- | --- |
| Sky whale | Hook it for a tow or a swing | It can dive and drag you below a rival |
| Merchant ship | Take its cargo or follow it to a dock | Its escort may turn on you |
| Drifting wreck | Spare planks or a better hook spool | Your crew leaves the helm |
| Storm | Cross unseen behind the rain | Lightning shows your sail |
| Meteor shower | Salvage metal from a fresh impact | Rivals see the trail too |

Ten ships share a world. Computer-controlled ships fill the empty slots, and merchant ships and their escorts count toward the ten. When players fill every slot, more wrecks and whales replace the missing merchants. Computer-controlled ships only leave when out of sight and out of combat.

## The ship

Every station is sized for someone walking the deck on PC. The walk between stations is part of the fight.

- **Wheel:** sets the turn and stays where you leave it, with a notch at centre.
- **Height lever:** sets the height rudders to climb, level or descend. They need forward speed, and a stopped ship holds its height.
- **Sails:** set by length and by angle to the wind.
- **Boiler:** burns fuel cans for a fast climb, and holds the power cut.
- **Cannons:** one on each side.
- **Hand pump:** clears pressure from the hull.
- **Bow hook:** fires the grappling line.

### Changing height

| Move | Starting value | Cost |
| --- | --- | --- |
| Cruise | 12 m/s forward | Depends on wind and sail trim |
| Climb | 2 m/s up at full speed | Less at lower speed |
| Descend | 4 m/s down at full speed | Less at lower speed |
| Boost | 7 m/s up for 4 seconds, even when stopped | One fuel can, carried and loaded by hand |
| Cut power | Falls at up to 14 m/s | Little steering, and the hull heats up |

Power is cut and restored only at the boiler, so a crew has to stay near it to stop a drop. Stopping from full speed takes 28 m from the moment you restore power, including the one-second restart. A whistle sounds at 56 m, which leaves two seconds to react, and an urgent alarm sounds at 35 m. Both measure against the ground ahead of the ship, not only below it.

## The grappling hook

The hook is mounted on the bow and attaches to anything solid, including moving ships and creatures. Its range is limited, can be extended by an upgrade, and is measured in a straight line like cannon range. A slack line doesn’t pull.

- **Swing the ship:** hook a rock and the ship whips around it.
- **Ride the line:** clip on and swing across to an island or an enemy deck. You keep your momentum when you let go or when the line is cut.
- **Defend against it:** a crew hears the hook hit their ship and can cut the line with a cutlass.

**Falling:** fire a rescue flare to get back to your ship, even in mid-air. Any treasure you were carrying drops where you fired it, so the flare is not a cargo shortcut. If your ship sinks meanwhile, you return to its replacement. Lava kills you, and you respawn aboard.

## Ship combat

You win by holding a position where your cannon reaches them and theirs can’t reach you. This blind spot comes from where the ships are, and no part of the hull is a special weak point.

- **Cannon aim:** from nearly straight down to 10 degrees above level, on both sides. The bow and stern are blind.
- **Cannon shots:** they arc, leave the gun at 65 m/s and reach 120 m in a straight line from gun to target (starting values). Each ball is carried and loaded by hand.
- **Pistol and cutlass:** they threaten crew, boarders and repairs, but don’t open breaches in a hull.

**The lower ship** can cross under the keel, shoot exposed crew, swing around a rock, board by hook or escape downward.

**Running away is a normal ending.** This is a survival game, and many Sea of Thieves fights end with one ship escaping. Fights don’t need a forced finish, and all hull damage can be repaired until the ship sinks.

### Hot ram

Cutting power heats the keel, which glows white after a 70 m fall (starting value). A direct downward hit adds 60 pressure and three breaches to the ship below. The diver takes one breach.

The vent starts shrieking as soon as the drop begins, not when the keel is hot. In simulation the crew below needs that time: turning after 1 second avoided 97% of hits, but turning after 3 seconds avoided only 26%.

A lone captain on an undamaged ship can survive a hot ram by pumping before patching. With one breach already open, a lone captain can’t, though a crew of two still can. At 40 pressure or more, the hit sinks the ship outright. One collision counts as one hit, even if the hulls stay in contact.

### Damage and sinking

Damage works as in Sea of Thieves, with pressure in place of water and a hand pump in place of buckets. Steam escapes into the hull through each breach. Pumping lets it out, and patching stops the leak.

| Event | Starting value |
| --- | --- |
| Each open breach | Adds 2 pressure a second |
| Working the pump | Removes 8 pressure a second |
| Patching a breach | 5 seconds and one plank |
| Warning | 75 of 100 |
| Sunk for good | 100 of 100 |

### Sunk ships

Every boiler holds a sealed shard of the same buoyant stone that keeps the islands afloat. When a ship sinks, the shard breaks and holds the wreck in a pocket of weightlessness for 60 seconds (starting value).

Anyone can loot the wreck in that time, but the ship can’t be saved. Its fitted upgrades are destroyed, while loose treasure and supplies can be taken. A ship lost in lava leaves nothing to loot.

When the pocket fails, loose cargo falls with the local gravity, and lava destroys whatever it touches. A ship that reaches 100 pressure is sunk, even if a patch finishes at the same moment.

### Leaving the game

This follows Sea of Thieves.

- **Lost connection:** a solo ship stays in the world for [10 minutes](https://support.seaofthieves.com/articles/360035181454), with its cargo and fitted upgrades. Rivals can attack it, and the player can rejoin it.
- **Choosing to leave:** when the last crew member quits, there is no rejoining. The ship sinks and its loose cargo stays to be looted, which is how [Sea of Thieves players describe it](https://steamcommunity.com/app/1172620/discussions/5/821480129833211712/).

## Space

Gravity pulls outward and the wind is weak, so a ship keeps drifting the way it was going. The ship stays upright and its cannons still point down. Crews travel by hooking a mass below the hull, swinging, and catching the next one before letting go.

- **Space kit:** an anchor winch found only at surface foundries. It takes the place of one cannon and is lost with the ship.
- **Without the kit:** a ship can fly in, but will struggle to turn back.
- **Stolen kits:** a kit that isn’t fitted yet can be stolen and used, even by a crew that never visited the surface.
- **Drifting too far:** the ship is lost and the crew gets a new one.

**Why the ordinary hook isn’t enough:** it holds debris for one swing at a time. The space kit has two anchors, so a crew catches the next hold before releasing the last. If the second shot misses, the first anchor still holds.

## Build plan

The prototype is solo and offline, made in Godot and tested in an iPhone 17e’s browser. The finished game targets PC. The demo draws on stages 1–3 and tests controls from the first playable build. The table describes the wider roadmap. Stages 4–5 are outside the February submission.

| Stage | What gets built | What it must show |
| --- | --- | --- |
| 1. Flight | Islands, deck, sails, wheel, height, boost and power cut | One person can stop, climb, descend and land safely |
| 2. Hook | Ship swing, line ride and rescue flare | Early and late releases land in different places |
| 3. Fight | One enemy sloop, cannons, pistol, cutlass and the bell job | An attack from above, an escape below and one sale |
| 4. Survival | Breaches, pump, sinking, salvage and the hot ram | A repair that saves the ship and a loss that leaves only loot |
| 5. World | A storm, a foundry, a space route and a small wrapped map with ten ships | A full trip from the surface to space |

The [first flyable version](https://claude.ai/artifact/94oQoSZyMxzKg3M9HZcmgt) covers most of stages 1 and 2. It still uses its own earlier numbers, squeezed distances and sails without an angle.

### Tests to run in each stage

- **Flight:** change the sail angle and check that forward speed and climb rate change with it. Miss a ram and recover over flat lava and over a sloped spire.
- **Hook:** compare 45 m, 65 m and 140 m on the same course, with a rock turn, a moving-ship boarding and a missed approach.
- **Fight:** set a turn, leave the helm, take the clapper, put it down to use a station, come home under fire and sell it. Use a temporary hit marker until breaches exist.
- **Survival:** repeat the theft with one breach open. Log walking, aiming and missed touches separately.
- **World:** build one stretch with two covered climbs, and check whether one ship can watch both. Compare gold earned per minute in each zone, counting failed trips.

## What the simulations show

Height is a strong advantage, and the 120 m cannon range gives the lower ship a real chance to live. Each row is 1,000 one-on-one fights using the starting values above, each varied by up to 15%. Fights stop after 15 minutes, and an unfinished fight is an acceptable result.

| Setup | Higher ship sinks the other | Lower ship sinks the other | One ship escapes | Time runs out |
| --- | --- | --- | --- | --- |
| Solo, 50 m gap, 120 m range (chosen) | 531 | 2 | 125 | 342 |
| Solo, 50 m gap, 350 m range | 945 | 34 | 9 | 12 |
| Crews of two, 50 m gap, 120 m range | 1 | 0 | 713 | 286 |

From a level start with 120 m range, 591 of 1,000 solo fights ended in a sinking, 280 in an escape and 129 ran out of time. An escape means staying out of cannon range for 60 seconds after shots were fired, with at least one ship trying to flee.

- **Aiming up barely helps the lower ship.** At 10 degrees, an arcing shot rises only about 6 m.
- **Two-person crews almost never sink each other** by cannon alone, because one person repairing keeps up with one gun. Those fights end by boarding or by one ship leaving.

The captains are simple bots in open sky with no wind or cover. Boarding, ramming, handheld guns and grappling are left out, and range is a hard cutoff. The hot ram result is a separate test of 4,000 drops per reaction time. Run settings and raw counts are kept in the project files as fight\_runs.json.

## Open questions

- [ ] How far should the hook reach? The build uses 140 m, and the other proposal is 45 m, or 65 m with an upgrade.
- [ ] Is a solo captain’s walk between stations manageable?
- [ ] Does the sky feel empty between islands?
- [ ] Is first-person swinging comfortable?
