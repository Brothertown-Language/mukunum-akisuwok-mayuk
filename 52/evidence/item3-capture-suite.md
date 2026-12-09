# SC-3 capture suite evidence — the #52 assembly (2026-12-09, the routed re-run state)

Executed per #52's R-3/SC-3 on the assembled chain (branch `feature/52-assembly-parity`). Route: the launcher (`./launch.sh` under Xvfb, `XVFB_RES` per size) + gdmcp (`project run`, `runtime screenshot --format png`, the runtime driving via `call_runtime_node_method` / `simulate_runtime_input_action`). Every session's audio routed through the private null sink (`gdunit_capture`: `PULSE_SINK` in the editor env + `pw-record --target <the sink's live node id>` started before the engine work and stopped after it). The capture-mandate discipline (developer directive 2026-12-09) carries its three-legged route verification per the SOP's mandate: the sink's existence verified before each launch, the route verified during each session (the running game's stream `target.object = gdunit_capture`), and both legs stored in the session's server-evidence files.

## The 1080p design-baseline captures (seven files)

| File | Surface / state | Verified composition (read at capture time) |
|---|---|---|
| `img-1080p-main-menu.png` | Main menu (entry) | The delivered entry: the red title bar (Title stylebox + 128), the five buttons with the focus row on Play Game, themed ink |
| `img-1080p-options.png` | Options (framework sub-menu) | Settings title (128 + stylebox), the three volume rows, Exit/Select/Adjust prompts (64) |
| `img-1080p-how-to-play.png` | How-to-play | The HTP title, the RTL body (64, black), Exit/Scroll prompts |
| `img-1080p-about.png` | About | The credit body (Body 48, black), Exit/Scroll prompts |
| `img-1080p-slot-select.png` | Slot select | The ten slots (64; slot 1 focused, active-game row focus-bar), Select/Erase prompts (64) |
| `img-1080p-hud-gameplay.png` | HUD in game (level 2, gameplay state) | Score HUD (96/12 + black) and challenge (64/10 + black) outlined runs; the level renders |
| `img-1080p-hud-paused.png` | HUD paused (the Paused overlay unhidden by the `btn_select` pause path — `main/Main.gd`'s `_on_World_pause_level` the sole unhider) | The PAUSED overlay (HudOverlay 128, the title-bar 9patch box, no ring), the focused Resume/Quit, the dimmed gameplay behind |

The Paused-state capture's route: the game started through the loader route (slot select → slot 1 → `Main.tscn`), then the `btn_select` input action — the pause path, not a direct visibility edit.

## The route verification per session (the mandate's three legs, stored)

| Session | Server-evidence file | Size binding (the Xvfb cmdline + the xdpyinfo dimensions, read during the session) | The mid-session route rows (stored) | Session WAV |
|---|---|---|---|---|
| 1080p baseline (the main suite) | — (the route's graph-level read recorded in this session's console trail: the editor + the game streams `target.object = "gdunit_capture"` verified while the game ran; the record cites the parity record's instrument trail) | the design baseline 1920x1080 (`XVFB_RES=1920x1080` at the launcher) | verified at the graph level during the session | `session-audio-1080p.wav` (361.9 s; profiled RMS 85–209 — boot, menu music through all six surfaces, in-game and paused audio) |
| 720p presence | `session-server-evidence-720p.txt` | `Xvfb :99 -screen 0 1280x720x24`; `dimensions: 1280x720` | the sink `RUNNING` + two routed streams (`target.object = "gdunit_capture"`) while the game ran | `session-audio-720p.wav` (107.1 s; RMS 81–191 — boot + menu music) |
| 4K presence | `session-server-evidence-4k.txt` | `Xvfb :99 -screen 0 3840x2160x24`; `dimensions: 3840x2160` | the sink verified + two routed streams while the game ran | `session-audio-4k.wav` (68.1 s; RMS 110–258 — boot + menu music) |

The session logs (`session-log-{1080p,720p,4k}.log`) are the launcher's stdout — they carry the boots and the editor console rows but never name the server resolution (the launcher's output surface does not print it); the size binding lives in the server-evidence files' instrumentation above (the Xvfb process rows + the xdpyinfo dimension reads + the game-window geometry rows, all captured during the running sessions).

## The 720p and 4K presence frames

`img-720p-main-menu.png` and `img-4k-main-menu.png` — the delivered entry composition at each size's session. The content-viewport form is identical across the sessions (the runtime screenshot's viewport 1783x1003 at all three servers) — the window-mechanics account: `project.godot`'s `window/size/mode=4` + the 1920x1080 overrides pin the requested window, the exclusive-mode request falls back under the WM-less Xvfb, and the `canvas_items` stretch content-scales the design into the window's kept-aspect content area (the #46-era form: the earlier 4K captures read the same mechanism at 1854x1043). No scaling divergence between the servers: the composition renders identically; the server-size evidence is the three sessions' boots at the named servers. A display-mode divergence found under a real display routes to a finding per the spec's edge contract — none revealed itself in these sessions' pixels.

## The audio-route instances record (the mandate's disclosure)

1. **The pre-mandate session** (the first 4K presence, 2026-12-09): ran unrouted (no sink, no capture; the menu music reached the default output). Its presence frame was superseded by the routed redo below.
2. **The launcher's idempotence window** (the mandate's first activation): the routed relaunch found the pre-mandate editor alive and kept it (one more brief unrouted window until the teardown); the routed sessions began after the teardown.
3. **The dead-name leak** (the presence re-run session pair, 2026-12-09 — the witnessed failure the SOP's three-legged verification now guards): the null sink's premature unload between two campaign sessions left the redo launches carrying `PULSE_SINK=gdunit_capture` against a missing sink — the engine degraded to the default output (the menu music played to the developer's desktop) and the recorder's dead `--target` fell back to capturing the default monitor (both redo WAVs carried the music via the wrong route). Remediation: the sink re-created, the recorder's node id re-resolved from the live graph (138 → 140), and both presence sessions re-executed with the before/during route verification stored (`session-server-evidence-{720p,4k}.txt`); the replacement WAVs (`session-audio-720p.wav` 107.1 s, `session-audio-4k.wav` 68.1 s) are the routed re-runs' own captures, carrying the audio through the private sink. The route-verification rows above are the stored proof of the fixed state.
4. **The sink disposition**: unloaded at the end of the assembly campaign's engine work (index 536870916 unloaded; no idle fixture survives).
