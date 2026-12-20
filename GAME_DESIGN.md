# Designing a good smash

## The first minute

Barry starts at a junction with two parked vehicles, Little Bottom Council and a row of nearby shops. An ordinary punch can wreck a car. A tower takes several hits. Pick between spending the Belly Flop cooldown early for a quick combo or keeping it available when the tanks arrive.

Barry starts 15 m tall with 100 health, 100 stamina, 10 strength and 7 m/s walking speed. Mouse players can strafe while aiming. On touchscreens, each giant turns towards the movement finger independently of the camera. Directional attacks use the last touch heading. The fixed left stick steers relative to its centre. Street touches steer relative to the giant’s projected feet with a small dead zone and compensation for perspective. His 2.2× sprint reaches 15.4 m/s. The camera pulls in immediately against building bounds and eases back out.

## Special Delivery

Grab selects the closest eligible vehicle within 14 m times giant size. The office challenge prefers buses within reach. The HUD and pickup use the same selection rule. Dragging from Throw uses the street steering projection without moving the giant. The movement finger can still control walking during a throw.

The guide samples a flight roughly every 75 ms while carrying an object. It filters nearby blocks and movers down to a corridor and tests points along the arc against the same collision volumes used in flight. Gravity, size and throw upgrades affect the forecast. Different simulation steps, motion during windup and moving targets can change the actual impact.

## Maximum Mayhem

All giants use the shared momentum controller. Jumps cost 15 stamina and launch at 28 m/s times the square root of the size multiplier. Sandbox gravity changes the arc. The camera follows 68% of the vertical movement and the shadow stays on the street. Ground attacks target street level. Jumping can dodge them, but intact building footprints block movement even in midair. Stomp while airborne to dive. The landing hits for 4.4 times power within 24 m before upgrades and size scaling.

A five-metre sprint enables one ram against a shop, house or petrol station. Ramming costs 12 stamina and deals 4.5 times power. Low Sandbox strength can leave the wall standing. Holding Punch for 0.75 seconds after starting a punch winds up a second strike. Release to hit a 14 m radius centred 14 m ahead for 3.5 times normal punch damage.

Static objects are indexed in 40 m blocks. Each blast or projectile snapshots intersecting blocks and all mobile objects so chain reactions can safely remove targets. The heaviest slab in a tall collapse can travel into the next block. Its landing hits within 12 m for up to 48 damage. A fuel tanker earns 180 base points and triggers a 30 m explosion. A thrown stone earns points for targets it breaks, never for breaking itself.

Two trains run opposite ways along the east side of town. They wrap at the map boundary and can be thrown. Footbridges are breakable scenery. Each of 13 road crossings has two breakable barriers. The railway controller checks both trains across the map boundary and lowers the arms 2.5 seconds before arrival. They reopen after both trains clear the crossing by ten metres. Carried, airborne and destroyed trains stop triggering barriers. Each side controls its incoming lane independently. The gates control civilian braking. Giants and responders can still pass.

Cars, buses and tankers can cause a train crash when crossing through a broken gate or when placed on the rails with Block. Normal traffic at intact crossings cannot trigger a crash. Block chooses the earliest arriving train on a track within 14 metres times giant size. The vehicle stays there until picked up, destroyed or hit. A collision wrecks the train, awards a 1,000-point Off the Rails bonus and launches the vehicle outwards using the thrown-vehicle simulation. Discoveries persist outside Sandbox.

Away from the railway, drivers use the existing lane scan to check for traffic within ten metres of their intended merge point. Cars already on a crossing keep moving when the signal changes. A 150-second lighting cycle changes sky, haze, sunlight and ambient colour five times a second.

## The Kong of Rock and Rubble

This giant monkey is available immediately. His base stats are 115 health, 90 stamina, 12 strength and 4.7 m/s walking speed. Power Chord hits a circle of radius 23 m centred 23 m forward. Size scales both distances. Aim down a street to catch both frontages. The guitar sound combines a root, fifth and octave with soft clipping.

## Punch chain

Each punch starts a 0.95-second window for the next input. A tap in the last 0.18 seconds of the first or second swing queues the follow-up. The second swing is a cross unless the giant is carrying something. The third hits a 12-metre radius centred 12 metres ahead before size upgrades. This chain counts swings independently of the Havoc streak, so players can start winding up while approaching a target.

## Audio and rubble

Six music voices run separately from six player effects and ten positional sounds. The camera hears distant collapses, crowd reactions, vehicle crashes and enemy hits with distance attenuation. The mixer saves gains in 5% increments. A legacy music-off preference starts at zero. The web build also stores the three levels in localStorage on slider release so a refresh during the filesystem write preserves the mix when browser storage is available.

Each cleared building uses one cached rubble mesh selected from three low brick piles and three taller concrete variants. Piles rotate in quarter turns and disappear beyond 105 metres. The falling floor simulation still handles landing damage.

## Granzilla

Banking any positive Rampage or Survival score unlocks Granzilla. The save loader also recognises high scores from the first beta. All six giants share purchased upgrades. Granzilla trades durability for stamina with 85 health, 125 stamina, 9 strength and 6 m/s walking speed. Handbag Hurricane lasts 1.65 seconds. Each revolution strikes a wider area at 20, 23 and 26 metres before size scaling. Movement continues throughout the attack.

## Toddler Terror and The Abomination

Toddler Terror trades health (80) and strength (8) for speed (8 m/s) and stamina (140). Temper Tantrum follows the player for two seconds. The first three landings hit within 21 metres for twice the effective strength. The last reaches 30 metres and deals four times strength.

The Abomination has 145 health, 13 strength, 80 stamina and a speed of 5.5 m/s. Mutant Roar hits in all directions for 3.2 times strength within 38 metres, cancels attack warnings and delays new attacks for at least 2.5 seconds. Both specials scale with giant size. Winning the Brenda challenge unlocks the mutant outside Sandbox.

## Mega Chav and Big Brenda

Mega Chav starts with 95 health, 110 stamina, 11 strength and 7 m/s speed. His kick sends nearby vehicles ahead at 66 m/s before upgrades and hits structures inside a circle with a 15-metre radius, centred 14 metres in front of him. Kicked vehicles survive the initial kick and can strike a second target.

Big Brenda starts with 310 health. She cycles through a hook, a wider slam and a quake centred at her feet. Below half health she closes the gap faster, leads the target more and shortens recovery from 1.85 to 1.05 seconds. Dodge before the countdown ends and hit her during recovery. The quake has a 1.65-second warning. At impact it deals 18 damage inside a 22-metre radius. Jumping at least two metres inside the ring staggers Brenda for two seconds and doubles incoming damage. Radius and required clearance scale with giant size. Running outside the ring avoids damage without triggering a counter. The boss challenge isolates the fight. During regular play existing attackers remain, and reinforcements wait for the boss fight to finish.

## Little Bottom

The 480 m grid has 40 m blocks and a 7 m outer movement margin. Districts affect building selection and signs. The railway and footbridge use simple props. The minimap shows nearby buildings in grey, vehicles in gold and threats in red.

Buildings start intact. As health falls, modular floors shear sideways, compress, then disappear from the top. The final hit propels visible floors away from the impact and leaves persistent rubble. Up to 48 floors can fall at once. The highest released floor from each building deals landing damage based on vertical speed. Throws use collision steps of roughly 1.5 m or less and a higher damage multiplier for heavy vehicles. Short hit-stop, procedural percussion, pooled fragments, dust and a score popup mark the impact. Petrol and vehicles propagate damage. The destroyed object leaves the target list before secondary damage runs.

| Target | Base Havoc |
|---|---:|
| Streetlight | 10 |
| Car | 25 |
| Bus | 75 |
| House | 150 |
| Shop | 250 |
| Tank | 350 |
| Office | 500 |
| Helicopter | 750 |
| Tower | 2,000 |
| Robot | 5,000 |

Each destruction adds one to the multiplier up to 20. Five quiet seconds reset it. The announcements change at 2, 3, 5, 10 and 20. The response advances at 1, 5, 12, 22, 36, 55 and 80 destroyed objects. Counting objects keeps high combos from immediately skipping every response tier. Standard attackers lock their targets for 1.6 seconds. Move outside the warning ring before impact.

Ground units spawn on a five-metre navigation grid. Each building blocks its footprint plus clearance. When a building collapses the next path request accounts for the new opening. Ground units check for a clear shot before attacking. Nearby mobile responders spread apart, while aiming units and roadblocks stay fixed. Helicopters circle between bursts. Both aircraft types check their corners against building plots and climb before entering a roof footprint. Jets fly through after firing. Tanks, jets and rivals predict movement when placing the warning ring, which stays fixed until impact.

Petrol forecourts ignite a 30 m blast, damaging nearby cars and buildings. Six reusable fireball meshes keep chains bounded visually. Smashing Little Ben or the Bottoms Up wheel adds 1,000 bonus Havoc per landmark. Outside Sandbox the discoveries also appear in Statistics.

## Modes and rewards

- Rampage lasts until the giant falls or the player ends the run.
- Survival raises the minimum response every 22 seconds. Both scored modes award one coin per 160 points plus two per object, and one XP per ten points, rounded down.
- Each of eight upgrades has five ranks. The next purchase costs 30 times the square of the new rank. Size increases visible scale, reach and damage together.
- Sandbox ignores purchases, grants invulnerability and exposes six independent options. End and replay to rebuild the city. No coins or XP accrue.
- Challenges save completion and the lowest winning simulation time separately for each mission. Pauses and hit-stop do not count. The car mission adds parked targets. The tank mission holds the response at level four. The rail mission starts the giant at the central crossing. The two trains arrive after three and nine seconds. Destroy both within 30 seconds to win.

## Extension points

The main scene owns the session in scripts/game.gd. Register playable models in ROSTER there. All characters extend scripts/giant.gd. City delegates routing to streets.gd and falling floors to collapse.gd. A giant supplies stats, build, animation, hand attachment and damage reaction. City owns entities, points and districts. Art batches coloured geometry by mesh key. Effects owns reusable debris, constrained ragdoll parts and sound voices. HUD translates both input schemes and draws menus, combat warnings and the minimap. Keep network services out of the local save path.

The web export disables threads. Keep the web spatial indexer's threaded culling threshold above the instance count. In Godot 4.3 crossing the default threshold can leave a visible HUD over an empty sky. Run the browser test whenever changing the map or renderer.
