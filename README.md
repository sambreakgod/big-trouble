# BIG TROUBLE

**Small city. Big problem.** A third-person destruction game by BreakGod Studios. Take Big Barry through Little Bottom, throw a double-decker into an office and see how long you can keep a combo going.

## Play

Import `project.godot` in **Godot 4.3 stable** and press F5. For the web build, download the **big-trouble-web** artifact from the Actions run, unzip it and serve the folder over HTTP. Use a WebGL 2 browser with site storage enabled. Hold phones in landscape.

| Action | Desktop | Touch |
|---|---|---|
| Walk and look | WASD and mouse | Left stick and right swipe |
| Sprint | Hold Shift | Hold Run |
| Punch | Left click | Punch |
| Stomp | Space | Stomp |
| Grab or throw | Right click twice, allowing the pickup to finish | Grab then Throw |
| Belly Flop | Q | Flop |
| Pause | P or Escape | II |

Start with the car just ahead. Turn towards the council building on the right and launch the car. When the police turn up, move out of the red rings. Use Belly Flop amid a crowd for a big combo. End a Rampage through Pause or lose all health to bank the reward.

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
```

Pull requests to main run the Godot checks and attach the web build. Pushes to main also deploy through GitHub Pages with GitHub Actions as the publishing source. The browser suite runs separately.

## Scope

The beta includes Rampage, configurable Sandbox, Survival and six Challenges. Big Barry is the only playable giant. Vehicles follow straight lanes. Enemy pursuit and crowd movement can cross buildings. Effects and sounds are generated in code. Web and touch use a simplified shadow. Native phone packages, physical device performance and browsers outside Chromium still need validation.

See [game design](GAME_DESIGN.md), [roadmap](ROADMAP.md), [changes](CHANGELOG.md) and [Sam's playtest guide](docs/FOR_SAM.md). The original models use primitive geometry. Anton and Barlow Condensed are bundled under their respective SIL Open Font Licenses in assets.
