# The gdUnit audio probes cannot pass under the headless runner — the harness forces Godot's Dummy audio driver (root-caused), plus one genuine focus-hook audibility finding

## Summary

Trunk's committed gdUnit suite went red today (2026-12-08) in `test/P5MenuAudioProbe.gd` — 2 of 35 test cases failing — on a clean checkout of the current trunk tip (`5eb6667`, no local changes; reproduced deterministically across four runs of the documented runner `bash scripts/run-tests.sh`). Root-cause diagnosis (executed, in-engine, with instrumented probes) shows the failures are **not a content regression**: the harness's own invocation makes the probes' instrument physically incapable of passing.

## Root cause (executed evidence)

The runner invocation is `"$GODOT_BIN" --headless --ignoreHeadlessMode -c -a res://test` (via `scripts/run-tests.sh` → `addons/gdUnit4/runtest.sh`, which forwards `--headless` verbatim to the engine).

1. **`--headless` binds Godot's Dummy audio driver.** `AudioServer.get_output_device_list()` inside the run returns only `["Default"]` — no real devices — and `get_bus_peak_volume_left_db` reads only the driver floor while a stream plays (the probe's own playback-position advanced; the bus peaks stayed at −200 dB then the −80.41 idle floor — the engine mixes positions but the dummy driver emits no peak data).
2. **The audibility probes' instrument is a bus-peak read** (`assert_float(peak).is_greater(-40.0)`); under Dummy it reads silence by construction — any implementation passes identical. The probes were authored and recorded green under a windowed/real-driver invocation (report_128, 2026-12-07), not under the committed headless wrapper.
3. **A/B evidence**: the identical probe suite run with `--headless --audio-driver PulseAudio` (real driver, still headless, no display involved) reads the played blip at real level (−17.38 dB → −37.5 → −54.08 across the stream window; `test_sfx_chain_audible_through_shared_listener` **PASSED**) — while `--headless` alone reads −200 → −80.41 floor and fails. Also verified: blocking Pulse entirely (`PULSE_SERVER=localhost:59999`) changes nothing under bare `--headless` (dummy-bound, pulse never contacted).

## Second finding: the focus-move hook is genuinely silent under a working instrument

With the real driver forced, `test_main_menu_focus_move_hook_blips` still fails at its assertion line 58 with peak −100.0 (nothing audible within its 12-frame window). The instrument now works (the sibling test passes, and the capture rig records the suite's audio), so this is a **current behavior fact, not an instrument artifact**: the framework main menu's focus-move hook plays no audible effect in the gdUnit window. Review-capture WAV of the run is attached as evidence. Root-causing this belongs to this ticket's work cycle.

## Proposed fix route (decision belongs to the ticket's own cycle)

- The harness's gdUnit invocation gains the explicit real audio driver: `--audio-driver PulseAudio` (engine honors it alongside `--headless`; no display required, no windows on any display — verified).
- Probes needing to record route their process to a private null sink via `PULSE_SINK=<sink>` env (`AudioServer.set_output_device` also works) — the routed-audio review-capture SOP is now documented in the repository AGENTS.md (null sink + `pw-record` monitor capture; pulse-protocol `parec` against the monitor is broken on pipewire-pulse 1.6.2 and is not the SOP route).

## Constraints honored by the fix

- Build/test exclusivity: the change lands in `scripts/run-tests.sh` (the documented runner) — no alternative toolchain.
- The route needs no display; never the main display.
- The suite stays the same committed gdUnit suite; no test semantics change.

## Reproduction

```
bash scripts/run-tests.sh     # exit 100; P5MenuAudioProbe: 2 failures (deterministic)
# vs (scratch demonstration, headless, real driver):
# $BIN --headless --audio-driver PulseAudio ... runtest.sh -a res://test/P5MenuAudioProbe.gd
#   test_sfx_chain_audible_through_shared_listener PASSED
#   test_main_menu_focus_move_hook_blips     FAILED (peak -100.0 — genuine)
#   test_boot_settings_setters_reach_buses   PASSED
```

Discovered during issue #49's baseline (the failing baseline was diagnosed, not coded around).

🤖 OpenCode (ollama-cloud/glm-5.3-flash)
