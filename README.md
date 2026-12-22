# BIG TROUBLE

**Small city. Big problem.** A third-person destruction game by BreakGod Studios. Take one of six giants through Little Bottom, throw a double-decker into an office and see how long you can keep a combo going.

![The Kong in City Centre with the touch controls in Fast mode](docs/screenshots/kong-gameplay.png)

## Play

Import `project.godot` in **Godot 4.3 stable** and press F5. For the web build, download the **big-trouble-web** artifact from the Actions run, unzip it and serve the folder over HTTP. Use a WebGL 2 browser with site storage enabled. Hold phones in landscape.

| Action | Desktop | Touch |
|---|---|---|
| Walk and aim | WASD and mouse | Hold the street and drag, or use the left stick |
| Rotate camera | Mouse | Swipe the minimap or drag a second finger while moving |
| Sprint | Hold Shift | Hold Run |
| Jump | E | Jump |
| Ground slam | Space while airborne | Slam while airborne |
| Punch | Left click | Punch |
| Charged follow-up | Hold left click, release at the prompt | Hold Punch, release at the prompt |
| Stomp | Space | Stomp |
| Grab or throw | Right click twice, allowing the pickup to finish | Tap Grab, then tap Throw or drag from Throw and release |
| Block a nearby track while holding a car, bus or tanker | R | Block |
| Giant special | Q | Flop, Spin, Riff, Kick, Fuss or Roar |
| Pause | P or Escape | II |

On touchscreens, hold a spot on the street to walk and turn towards your finger. Drag around the giant to steer. Lift to stop and keep facing that way. Use the mint minimap arrow to check your aim before punching or throwing.

Start with the car just ahead. Turn towards the council building on the right and launch the car. When the police turn up, move out of the red rings. Use Belly Flop amid a crowd for a big combo. End a Rampage through Pause or lose all health to bank the reward.

### Little Bottom after dark

Watch the big wheel turn behind your giant on the title screen. In Sandbox, head to Little Ben and wait for the street lamps, clock face and shop windows to light up. The sky changes from day to night and back over 150 seconds of play.

Auto uses Fast on web and touch devices. Both graphics modes keep the character outlines, coloured light and full-resolution controls. Quality adds dynamic shadows and a full-resolution 3D view.

### Beta 0.9 • Special Delivery

A gold arrow marks the vehicle you can grab. Once you pick it up, follow the dots to the impact ring. Gold means street. Mint means a predicted hit. The label under your health shows what you're holding and what you're likely to hit. Traffic can move before the throw lands.

Try **Challenges → Bus into an office**. Grab at the starting junction to pick up the bus. On touch, drag from **Throw** towards the base of the council building on the right. Lift when the label reads **BUS > OFFICE**. On PC, turn with the mouse and right-click to launch.

### Beta 0.8 • Last Train to Little Bottom

Open **Challenges → Wreck both trains**. You have 30 seconds. Follow the two large gold dots on the minimap. Both trains pass through the starting crossing, one from ahead and one from behind. Try Stomp just before each arrival.

Try the **Off the Rails** secret. Grab the bus at the starting crossing, then press **R** or tap **Block**. The mint ring shows where the bus will land. The next train on that track launches the bus into the street. The crash awards 1,000 extra Havoc Points and counts towards the mission.

Across all modes, striped gates lower as trains approach. Listen for a horn near the crossing. Smash a gate for 40 base Havoc Points and release the waiting lane once the traffic light is green. A vehicle crossing through a broken gate can also wreck a train.

### Beta 0.7 • Counterpunch

Choose **Challenges → Beat Big Brenda**. Dodge the hook and slam. On her third attack, wait for the gold **Jump Now** banner and press **E** or tap **Jump**. Stay inside the quake ring and keep your feet off the ground until the mint banner appears. Then slam down for double damage.

The Challenges menu now shows your fastest successful time for each mission. Older saves keep their completion marks until you set a time.

### Beta 0.6 • Maximum Mayhem

Press **E** at the opening junction, then hit **Space** in midair to slam into the street. On mobile, **Jump** changes the Stomp button to **Slam**. Sprint five metres to see **Ram Ready**, then run straight into a shop or house. Offices still stop you.

Use Grab near a helicopter or a red fuel tanker. If there are no vehicles in reach, grab a chunk from a collapsed building. Each rubble pile supplies one throw. Head east to Little Bottom Rail for two moving trains and three destructible footbridges. A full day lasts 150 seconds of gameplay.

### Beta 0.5

Tap Punch three times in rhythm or use three left clicks. Follow the gold timer. The third punch becomes a **Haymaker** that hits a wider area for 2.5 times normal punch damage. On touch, the button changes to **Smash** when ready.

Drag Master, Music or Effects in Settings to adjust the mix. Release to hear a sample. Use headphones to hear where cars crash and floors land.

### Beta 0.4

Choose **Giants → More Giants → Toddler Terror**. Sprint between buildings while pressing Q or tapping **Fuss** once. The fourth landing has the longest reach.

Win **Challenges → Beat Big Brenda** to unlock **The Abomination**. Existing challenge wins count. Use **Roar** just as an enemy starts aiming to cancel the attack. Try either giant immediately by cycling the name in Sandbox.

### Beta 0.3

Big Barry now walks at 7 m/s and sprints at 15.4 m/s before upgrades. Pick **Mega Chav** in Giants and press **Q** or **Kick** to launch vehicles at the buildings ahead. Choose **Challenges → Beat Big Brenda** to fight the rival boxer immediately. She also appears at response level seven.

In **Settings → Graphics**, Auto chooses Fast on web and touch devices. Fast reduces 3D resolution, draw distance and lighting cost while keeping the HUD at full resolution. Quality restores full resolution and dynamic shadows. Use Fast if a busy junction starts to stutter.

### The Kong of Rock and Rubble

![The Kong of Rock and Rubble on the Little Bottom skyline](docs/screenshots/kong.png)

Open **Giants** and choose **The Kong of Rock and Rubble**. He is available from the start. Line up a row of buildings and hit **Q** or **Riff** to send a Power Chord down the street. His gold boots trade a little speed for extra health and strength.

### Unlock Granzilla

Bank any positive Rampage or Survival score, then choose **Giants → Granzilla**. Returning players with a saved high score already qualify. To try her immediately, open **Sandbox**, tap the giant name beside **Start Sandbox**, then start. Sandbox selection leaves your regular choice unchanged.

Granzilla has more stamina and less health than Barry. Keep moving while her handbag spins. Three expanding hits can finish off buildings and catch approaching responders. A yellow countdown around an enemy warning shows how long you have to dodge. Change direction when tanks or jets lead your movement.

## Build and test on Linux x86-64

Bash, curl, unzip, GNU coreutils and about 2 GB of free disk are needed. The installer downloads the official editor and export bundle, checks pinned SHA-512 hashes and extracts the single-threaded web templates.

```sh
export GODOT_HOME="$HOME/.local/share/big-trouble-tools"
bash tools/install.sh
bash tools/check.sh
python3 -m http.server 8181 --bind 127.0.0.1 --directory build
```

The check script imports assets, runs the headless gameplay suite with an isolated save, then exports Web. The browser regression suite starts its own temporary HTTP server. Use an environment with Python, Playwright, Pillow and Chromium.

```sh
python3 -m pip install playwright pillow
python3 -m playwright install chromium
python3 tests/browser.py
python3 tests/benchmark.py
```

Pull requests to main run the Godot checks and attach the web build. Pushes to main also deploy through GitHub Pages with GitHub Actions as the publishing source. The browser suite runs separately. See [performance measurements](docs/PERFORMANCE.md) for the benchmark setup and its limits.

## Scope

The beta includes Rampage, configurable Sandbox, Survival and eight Challenges. Six giants are playable. Civilian vehicles brake at junctions and yield to occupied lanes before ordinary left turns. Cars can still overlap at merges and pedestrians follow fixed pavement loops. Ground responders spread out but can still bunch up in tight spaces. Aircraft climb over building plots and use simplified flight paths. Effects and sounds are generated in code. Fast mode uses a simplified shadow. Native phone packages, physical device performance and browsers outside Chromium still need validation.

See [game design](GAME_DESIGN.md), [roadmap](ROADMAP.md), [changes](CHANGELOG.md) and [Sam's playtest guide](docs/FOR_SAM.md). The original models use primitive geometry. Anton and Barlow Condensed are bundled under their respective SIL Open Font Licenses in assets.
