# SC-3 capture suite evidence — the #52 assembly (2026-12-09)

Executed per #52's R-3/SC-3 on the assembled chain (branch `feature/52-assembly-parity`). Route: the launcher (`./launch.sh` under Xvfb, `XVFB_RES` per size) + gdmcp (`project run`, `runtime screenshot --format png`, the runtime driving via `call_runtime_node_method` / `simulate_runtime_input_action`). Every session's audio routed through the private per-session null sink (`PULSE_SINK=gdunit_capture`, the env verified inside the editor process at `/proc/<pid>/environ`) and captured by `pw-record --target 138` started before the engine work and stopped after it — the capture-mandate discipline (developer directive 2026-12-09; the SOP's mandatory per-session route).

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

## The SOP presence legs (the three-size discipline)

| Session (log) | Xvfb server (session log names it) | Presence frame | Session WAV (route evidence) |
|---|---|---|---|
| 1080p baseline | 1920x1080 | the seven baseline captures (the table above) | `session-audio-1080p.wav` (361.9 s; profiled RMS 85–209 — boot, menu music through all six surfaces, in-game and paused audio) |
| 720p | 1280x720 | `img-720p-main-menu.png` (the delivered entry composition) | `session-audio-720p.wav` (168 s; RMS 177–440 — boot + menu music) |
| 4K | 3840x2160 | `img-4k-main-menu.png` (the delivered entry composition) | `session-audio-4k.wav` (74 s; RMS 47–151 — boot + menu music) |

Each session log (`session-log-{1080p,720p,4k}.log` — the launcher's stdout) names its Xvfb server size; the editor process env carried `PULSE_SINK=gdunit_capture` (verified per session). The sink's routed state was verified at the graph level during the 1080p session (the running game's stream `target.object = "gdunit_capture"` — `Godot Engine Editor` and `Mukunum Akisuwok Mayuk` both routed).

## The window-mechanics finding (a display-condition record, not a defect)

The game window's framebuffer at every server size reports the same content-viewport form (the runtime screenshot's viewport 1783x1003 at the 4K, 1080p, and 720p servers alike): the project's window overrides (`window/size/mode=4`, the 1920x1080 overrides) determine the requested window, the exclusive-mode request falls back under the WM-less Xvfb, and the `canvas_items` stretch content-scales the design into the window's kept-aspect content area (the #46-era form: at the earlier 4K captures the same content-viewport behavior read 1854x1043). No scaling divergence between the servers: the composition renders identically; the server-size evidence is the three sessions' boots at the named servers. A display-mode divergence found under a real display would route to a finding per the spec's edge contract — none revealed itself in these sessions' pixels.

## The audio-route discipline record

- The 4K session that preceded the mandate (2026-12-09, before the developer's capture-mandate directive) ran unrouted — its menu music played to the default output and its audio was captured nowhere; its presence frame was superseded by this session's routed redo (`img-4k-main-menu.png` is the redo's frame). The mandate's first violation instance: the launcher's idempotence kept the pre-mandate editor alive across the first routed relaunch attempt (one more brief unrouted window until the teardown); both instances ended before the routed sessions began; the routed sessions above are the suite's evidence.
- The pre-suite baseline runner run (report_154) captured its own audio per the runner's committed rig (`reports/report_154/audio_capture.wav` delivered by the run).
