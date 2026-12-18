# Browser frame timing

Run `python3 tests/benchmark.py` after exporting Web. Use the same browser, renderer, viewport and host for both builds. Keep other graphics jobs idle. The script starts an isolated local server, opens Chromium with SwiftShader at 800 × 450 and emulates touch. The two screenshots in build let you check that the intended scene loaded.

## Beta 0.3 comparison

The benchmark selects Busy traffic and Crowded civilians in Sandbox, warms up for 18 animation frames, and collects 45 requestAnimationFrame intervals before and 45 immediately after tapping Belly Flop. The table gives the median and 95th percentile in milliseconds. Smaller values mean less time between frames.

| Scene | 0.2 median | 0.3 Auto median | 0.2 p95 | 0.3 Auto p95 |
|---|---:|---:|---:|---:|
| Busy junction | 450 | 200 | 483 | 200 |
| After Belly Flop | 400 | 150 | 483 | 200 |

These are individual cloud runs on a four-CPU software renderer. The 0.3 defaults render the 3D scene at 72% of each viewport dimension. The HUD retains its original resolution. Draw distance falls from 190 m to 143 m. Distant buildings use simpler geometry and the minimap refreshes its nearby-object list ten times per simulated second. Per-frame collision checks use nearby blocks.

The measurements include browser scheduling. They do not establish hardware GPU speed or phone performance. The software renderer still produced only around five frames per second at the busy junction. The two builds advance game time differently on slow frames, so the destruction samples cover different portions of the attack and recovery. Compare on physical phones and older integrated graphics before setting a frame-rate target.
