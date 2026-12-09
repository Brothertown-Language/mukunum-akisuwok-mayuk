# Evidence — #63 (one menu-audio stream at a time)

## Route record (session audio mandate, 2026-12-09)

- Campaign sink `gdunit_capture` created before the engine session
  (`null-sink`, description `gdunit-capture-probe`); live-graph node id 148.
- Leg (a) BEFORE: sink present (`pactl list sinks`), recorder target 148
  resolved from the live graph (`pw-dump`, recorder node 133/1006379) —
  never reused from memory.
- Leg (b) DURING: the runner's test child processes route their audio to
  `gdunit_capture` (`PULSE_SINK` in the runner rig #60); the runner runs
  inside the capture window and their peaks appear in the recorded WAV.
  The editor (gdmcp probe sessions) played no audio by itself.
- Leg (c) record: `route-wav-signal-segments.wav` — the full session WAV
  (`pw-record --target 148`, 42.4 s covering the final verification run under
  the sink) with the signal-bearing segments extracted (22 segments, 1.1 s,
  48 kHz mono; left channel). The full-length WAV covered the suite run's
  audio window; the long silent spans were not committed.
- `RED-run.log` — the pre-fix gdUnit run: 35 `Playback can only happen...`
  rows across the cycle sequence; every options open/close cycle settles at
  0 playing menu streams (expected 1); the defect demonstration for both RED
  legs.
- `GREEN-run.log` — the post-fix gdUnit run (both items landed): 36/36 test
  cases green, exit 0; the cycle sequence contributes zero error rows; every
  cycle settles at exactly 1 playing menu stream; peak ≤ 2 across all
  samples. The one residual `Playback...` row in both runs is the suite
  dispose-stage artifact, present identically in the pre-work baseline run
  (35 test cases, 0 failures) — outside the cycle sequence, not produced by
  this change's path.

## Instruments

- Committed headless gdUnit runner (`bash scripts/run-tests.sh`, #53
  PulseAudio binding, #60 capture rig). The authored test
  `test/MenuAudioOneStreamTest.gd` is tier `pr-validation` (marked at
  creation).
