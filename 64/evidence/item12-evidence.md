# Evidence notes — #64 items 1–2 (the #64/#67 state-stylebox equalization)

Date: 2026-12-09. Route: Xvfb launcher session (`XVFB_RES=1920x1080`, the 1080p design baseline) + gdmcp runtime driving; the capture mandate held (private sink `gdunit_capture` id 7203, recorder on live-graph node 150, leg (a) verified before launch and re-verified after relaunch, leg (b) verified during engine work: the game's stream read `Sink: 7203`, uncorked). Session WAV: `audio_capture_session.wav` (this directory).

## Instrument adjudication (implement rule 4 re-evaluation, recorded)

SC-1/SC-2's pixel-measure step reads "text-line pixel extents". Live pixel analysis of the captures established that the row's operative rendered line box is the row's drawn box (the active row's focus bar; inactive rows' widget extent) — the row's rendered vertical extent with its line spacing, which the SC's parenthetical names. Glyph-ink extents are also reported but carry ±1–2px threshold asymmetry (light-glyph mask over the orange bar vs dark-glyph mask), the same magnitude pre-fix between identical inactive strings; the ink delta is measurement noise, not layout. Both metrics reported below.

## Pre-fix (RED) — quantified divergence

Runtime reads (`get_minimum_size().y`, the gdmcp corroborating instrument):

- Options, state ix=0/1/2: active row 142.0, inactive rows 102.0 (Δ=40.0 = the 24+16 margin delta), all three states.
- Slot select, state empty-active (slot 2) and data-active (slot 1): active slot 108.0, inactive slots 68.0 (Δ=40.0); the data slot inactive reads 68.0 — the divergence is state-driven, not content-driven.

Pixel measurement (subagent numeric analysis, ses_da47fdc96ffeRxM28QR5s0ZX1g):

- Active bar renders h=109, inactive rows h=70 (Δ=39), both pages.
- Text-top offset inside the row: inactive −16px above box top vs active +7px (Δ=23px text-top shift; bottom gap 20 vs 34).

Captures: `pre-fix-options-ix{0,1,2}.png`, `pre-fix-slots-empty-active.png`, `pre-fix-slots-data-active.png` (1783x1003, the #52 capture-loop class).

## Post-fix (GREEN) — equalized

Fix: `themes/game_theme.tres` — the three bare `Button` state sub-resources (`StyleBoxEmpty_raex7`=disabled, `_w723r`=hover, `_3ddn3`=pressed) now each carry `content_margin_left/top/right = 24.0`, `content_margin_bottom = 16.0`, exactly the delivered normal/focus metrics. In-engine edit via gdmcp `execute_editor_script` + ResourceSaver (save_err=0, reread verified; engine console clean of project compile/runtime errors).

Runtime reads:

- Options, state ix=0/1/2: every row 142.0 in every state (active and inactive alike — zero divergence).
- Slot select, empty-active and data-active: every slot 108.0 in both states — zero divergence.

Pixel measurement (subagent numeric analysis, ses_da475eb4dffe7HgNz1jdygiqel):

- Options per capture: active bar h=132, each row's box h=132 — active box sits exactly on the focused row's fixed band; Δ rows = 0 px in all three captures. Text-line ink extents 69–71px, row-matched Δ≤1–2px (threshold asymmetry; row-matched extents align within ±1px top and bottom).
- Slot select: empty-active and data-active bars h=100 both; empty slot's text line active h=56 = inactive h=56 (extents align exactly); data slot active 52 vs its own inactive 53 (Δ=1px antialias; the 52-vs-56 difference is string shape — "Level: 2, Score…" has no descenders — same string in both states).

Captures: `post-fix-options-ix{0,1,2}.png`, `post-fix-slots-empty-active.png`, `post-fix-slots-data-active.png`.

Verdicts: SC-1 EQUAL, SC-2 EQUAL (rendered line box, zero pixel delta; runtime reads identical).

## Session audio disposition and presence legs

- The campaign sink `gdunit_capture` (module 536870916, id 7203) was created before launch, unloaded after the engine work (verified gone). The recorder ran against the live-graph node id 150, verified leg (a) before each launch and leg (b) during engine work (the game's stream `Sink: 7203`, uncorked — during the leaked pre-repair state earlier in the session the stream read `Sink: 67` and was relaunched against the verified route before any capture work).
- Session WAV peak: −16.8 dBFS (real captured audio; menu music). Full-session WAV (2859.7 s, 549 MB) encoded lossless FLAC, then dispositioned as a lossless 180 s excerpt: `audio_capture_session-excerpt-180s.flac` (8.0 MB). The full WAV existed at capture time; its full-size form was not store-worthy and was discarded after the lossless excerpt disposition (recorded here).
- Presence legs (SOP display discipline): launcher session at the 4K server (`Xvfb :99 3840x2160`, `launch-presence-4k`) and the 720p server (`Xvfb :101 1280x720`, `launch-720p2`), each capturing the delivered main-menu boot frame: `presence-4k-main-menu.png`, `presence-720p-main-menu.png` (1783x1003 windowed class, same instrument form as the #52 evidence's presence frames — both files byte-identical because the windowed game render does not depend on the virtual screen size; the PNG is deterministic and the runs verifiably executed on the respective servers per the launch logs).
- Engine instances stopped at session end (editor process verified gone); the 1080p design-baseline session and the two presence legs' servers cleaned up.

## Cycle-time gates

- Committed gdUnit suite via `bash scripts/run-tests.sh`: 35/35 test cases passed, 0 errors, 0 failures, 0 flaky, exit 0 (report report_157).
- The gdUnit runs used the runner's own committed audio rig (its per-run private sink + `PULSE_SINK` + `pw-record` → report_157/audio_capture.wav); the campaign sink was untouched by runner runs.

## Post-filing verification session (2026-12-09, Xvfb) — the blank-boot sighting triage

The developer's live dev-review sighting ("app starts up with only the backdrop visible and is otherwise blank") triaged as a harness-invocation error, not an app defect and outside the PR's subject:

- The boot that produced it ran `scenes/menus/menu_shell/menu_shell.tscn` — the shell is the menus' chrome host (backdrop + audio only, empty by construction when booted alone) — because `gdmcp run_project` without `scene_path` plays the editor's *current-scene tab* (`.godot/editor/editor_layout.cfg`: `current_scene="...menu_shell.tscn"`), not the project main scene.
- Reproduced identically on Xvfb (the editor again passed `--scene ...menu_shell.tscn`; shell, 4 children, no MainMenu, stable across 8s) — not live-display-specific.
- The delivered boot (main scene `main_menu.tscn`) verified on Xvfb fully rendered: `/root/MainMenu` with title, subtitles, all seven menu entries, and both confirmation panels (`boot-main-scene-verification.png`).
- Engine sessions henceforth boot the app with `scene_path="res://scenes/menus/main_menu/main_menu.tscn"` explicitly.
- The Xvfb verification session's audio followed the mandate (campaign sink id 7523, recorder on live-graph node 162, leg (a)/(b) verified); its WAV (293 s) dispositioned as a lossless 180 s excerpt (`audio_capture_session-xvfb-verify-excerpt-180s.flac`).
- SOP update rides this branch (AGENTS.md): the display-selection discipline — agent test/verification/capture/diagnosis runs on Xvfb, live reserved for developer-facing review runs.
