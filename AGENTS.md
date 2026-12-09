# AGENTS.md

## AGENTS.md — living guidance, always in scope

AGENTS.md files exist per folder so that this repo's docs and SOPs are in
the agent's scope based on what it is reading or doing; each one's current
coverage is listed in its own section below where useful. They are always in
scope for updates: any work touching a folder updates its AGENTS.md in the
same change — updating one is never deferred, never fenced off by another
document's scope statement, and no work declines an AGENTS.md update. The
single exclusion is the `.opencode/` deck checkout, which is read-only in
this repo by design (deck changes go through the deck's own governance).

## Agent floor

The agent instruction floor is the repo's `.opencode/` deck checkout — a
read-only mount in this repo: start from
[.opencode/AGENTS.md](.opencode/AGENTS.md) and read the floor it points to
before any work here. The deck owns floor-level function (hooks, skills, the
session-init/tooling surfaces under `.opencode/tools/`); it is never modified
from this repo's work.

## Studio layer

The game-studio agent layer is registered in
[opencode.jsonc](opencode.jsonc) — 11 working-tier roles (directors and
leads), and the top-level `studio-*` skill deny that keeps the studio cards
out of every non-director session.

- Role definitions: [.agents/agents/](.agents/agents/) — the 39 carried role
  files; the 11 registered working-tier files link their read-at-need
  specialist guidance.
- Studio skill cards: [.agents/skills/](.agents/skills/) — 37 `studio-`
  ID directories, admitted per director by function-matched allowlists.
- Rules: [.agents/rules/](.agents/rules/) — read-at-need; linked from the
  role files whose work needs them.
- Validators and loggers: [.agents/scripts/](.agents/scripts/) —
  standalone-callable.
- Session log store: [.agents/session-log/](.agents/session-log/) — the
  loggers' read/write store.
- Documentation set: [.agents/docs/INDEX.md](.agents/docs/INDEX.md).

## Build and check commands

Commands run from the repo root. The Godot project lives in
`mukunum-akisuwok-mayuk/` — see its own [AGENTS.md](mukunum-akisuwok-mayuk/AGENTS.md)
for the project's layout, authoring rules, and harness.

## Working-tree tracking (SOP)

- **All files needed for pull and redeploy are tracked at all times.** A
  tracked file is never left modified-but-uncommitted; a needed file is
  never left untracked.
- **Every file change a session observes is dispositioned in that session:**
  committed with its owning work, or reverted deliberately with the ground
  recorded. The disposition is never deferred to the developer and never
  parked as uncommitted residue. "Pre-existing" dirt names a disposition
  duty at first sighting, not an exemption.
- **The commit-time `git status` review against the staged set is the
  rule's standing mechanical check:** the staged set contains exactly the
  commit's intended files, and the working tree carries no dangling
  tracked-file state at session end. Engine-regenerated project files are
  specifically subject to this rule — see the Godot project's
  [AGENTS.md](mukunum-akisuwok-mayuk/AGENTS.md) regeneration rule for the
  enumerated class.

- `bash .agents/scripts/validate-assets.sh` — asset naming/format checks
- `bash .agents/scripts/validate-commit.sh` — staged-commit checks
- `bash .agents/scripts/validate-push.sh` — protected-branch push checks
- `bash .agents/scripts/detect-gaps.sh` — project-state gap scan
- `bash .agents/scripts/session-start.sh` / `session-stop.sh` — session
  context and end-of-session archive
- `bash .agents/scripts/log-agent.sh` — agent invocation audit trail
- `bash .agents/scripts/pre-compact.sh` — pre-compaction state snapshot

## Engine tooling (Godot project — `.godotengine/` + `.tools/gdmcp/`)

Engine interactions route through these commands; `docs/godotengine-directory.md`
owns the full contract (gdmcp-primary developer ruling, 2026-11-30 — the
`gdmcp` CLI is the agent's **primary interaction path** with the Godot
project; the binary is never invoked ad-hoc over that path):

- `docs/engine-reference/` — the curated Godot 4.7+ engine reference (#15):
  consult it before suggesting or writing any engine API — entrypoint: its
  README; version pin: `docs/engine-reference/VERSION.md`; deprecated API
  lookups: `docs/engine-reference/deprecated-apis.md`; validate its links
  after changes: `python3 scripts/check_engine_reference.py`
- `bash scripts/provision-godot.sh` — idempotent provisioning of the vendored
  Godot 4.7-stable binary (`.godotengine/`) and the `gdmcp` CLI
  (`.tools/gdmcp/bin/gdmcp`); run on any fresh clone before engine work
- `./launch.sh` — the engine launcher (#9): starts the Godot editor against
  `mukunum-akisuwok-mayuk/` for the `godot_mcp` plugin that `gdmcp` connects to
  — under an Xvfb virtual display by default (#43 R-13; the 4K default,
  3840x2160, per the dev-review directive 2026-12-07 so the sessions'
  displays match the developer's conditions; `XVFB_RES` overrides for the
  other SOP sizes); the display-check discipline: engine sessions always
  verify at the three SOP sizes — 4K, 1080p, 720p
  (`XVFB_RES=1920x1080` / `1280x720`) — 1080p is the design baseline
  (the 3.x game was developed against 1080p), 4K/720p check the scaling
  behavior around it; `LAUNCH_DISPLAY=live`
  opts into the caller's display. **The launcher starts the editor only —
  it never runs the game app for a developer review:** the app run rides
  the gdmcp route through the editor's play session
  ([docs/godotengine-directory.md](docs/godotengine-directory.md),
  the developer-review app run SOP), and the OpenCode session fence is
  never disabled (an agent-launched launcher is correctly client-fenced by
  design; the fenced client is OpenCode, never the game). **Display-selection discipline (dev-review
  directive 2026-12-09):** every test, verification, capture, and diagnosis
  run the agent executes plays on Xvfb — never the live display, whatever the
  speed or convenience reading; `LAUNCH_DISPLAY=live` is reserved for
  developer-facing review runs the developer asks for. When unsure which
  display a run belongs on: if the run's audience is an instrument or the
  agent (screenshots, SC captures, suite boot probes, runtime reads), Xvfb;
  if the run's audience is the developer reviewing the app in person, live.
  **Cleanup rule
  (2026-12-07):** stop editor instances when a session's engine work is done —
  per the engine-instance lifecycle section of `docs/godotengine-directory.md`
- `bash scripts/run-tests.sh` — the committed headless gdUnit4 runner (#3);
  reports land under `mukunum-akisuwok-mayuk/reports/report_N/`. The gdUnit
  invocation carries `--audio-driver PulseAudio` alongside `--headless`
  (#53), so every suite run binds a real audio driver while staying fully
  headless — the #46 audibility probes' bus-peak instrument reads real
  peaks on every run. Runner runs capture their audio by default (#60): the
  rig routes the test process through a private per-run null sink
  (`PULSE_SINK` in the gdUnit child's environment) and records it with
  `pw-record` into the run's report dir (`reports/report_N/audio_capture.wav`
  — at most one per-run WAV exists; each new run cleans the prior runs').
  Never a manual rig step for a runner run; engine/launcher sessions route
  per the Test-audio capture SOP below.
- `.tools/gdmcp/bin/gdmcp` — the gdmcp CLI (#8/#9); invoke from the repo
  root (PATH-prefixed), never via system PATH; `--help` lists its surface

### Test-audio capture and review SOP (2026-12-08, the #49/#53 routed-audio cycle; the capture mandate 2026-12-09 — developer directive)

How audio output is captured to a file for review. **The capture itself is
mandatory, never a review-conditional step (developer directive,
2026-12-09): every Xvfb-hosted engine session this repo's agent runs — the
launcher, the gdmcp probes, the capture suites, any session that drives the
engine under a virtual display — routes its audio to the private sink
(`PULSE_SINK`) and records the session's WAV with `pw-record` against the
sink's node, started before the engine work and stopped after it; an
Xvfb-hosted session whose engine audio carries no live or completed capture
record is out of discipline. The session's WAV dispositions with that
session's evidence (a store record's evidence root when the session works a
record; the runner's report dir for runner runs).** **The route's
three-legged verification (developer directive, 2026-12-09, after the
witnessed leak) — the route's existence is verified at three points of
every session carrying it, and the verification stores with that session's
evidence (a session server-evidence record): (a) BEFORE the launch — the
sink exists (`pactl list sinks` / the live graph resolve) and the
recorder's `--target` id resolves from the live graph at record time (the
node id is never reused from memory: it changes at each re-creation);
(b) DURING the engine's work — the running game's stream carries
`target.object = <the private sink>` (`pactl list sink-inputs`); (c) the
before/during rows store into the session's server-evidence record. The
witnessed failure shape (2026-12-09, the #52 assembly session): a
`PULSE_SINK` naming a missing sink silently degrades the engine to the
default output — the audio plays to the developer's desktop while the
recorder's dead `--target` falls back to capturing the default monitor — a
capture without a route, leak-shaped; no session launches against an
unverified sink name.** Suite runs capture their
own audio by default through the runner's rig (#60: the private per-run null
sink + `PULSE_SINK` + `pw-record`, the WAV landing in the run's report dir) — the manual rig below is the route for ENGINE/LAUNCHER SESSIONS (the launcher,
gdmcp probes), not for runner runs; the runner owns its suite's audio route.
Facts established with executed probes during #49's baseline
diagnosis; the fix cycle for the runner's driver binding is #53.

- **The engine runs headless with an explicit real audio driver.** Godot's
  `--headless` binds the Dummy audio driver, under which bus peaks
  (`get_bus_peak_volume_left_db`) read the silence floor while streams play —
  audio assertions are physically incapable of passing there. Adding
  `--audio-driver PulseAudio` alongside `--headless` selects the real audio
  server (verified in-engine: the played blip reads −17 dB on its bus); no
  display is opened and none is needed.
- **Route the test process to a private sink by env alone.** `PULSE_SINK=<sink>`
  in the test process's environment routes Godot's output to that sink —
  no engine code or project setting is involved.
- **The sink is private and campaign-bounded.** The sink persists across a
  work campaign — created before the campaign's first session, unloaded only
  when the campaign's engine work is done (`pactl unload-module <index>`) —
  no idle fixture survives. A premature unload between the sessions of an
  unfinished campaign turns every later session's route into the dead-name
  fallback shape the mandate paragraph records (the second witnessed
  failure, 2026-12-09). Create it once per campaign:
  `pactl load-module module-null-sink sink_name=gdunit_capture
  sink_properties="device.description=gdunit-capture-probe"`. Never call
  `pactl set-default-sink` — the developer's default output is never
  hijacked, and test audio never reaches it.
- **Never the main display.** This route is fully headless: no windows, no
  `:0`, no `--ignoreHeadlessMode`-windowed engine runs. Test runs of any
  shape that would open windows run on an Xvfb virtual display instead,
  never on the developer's main display.
- **Capture with `pw-record` against the sink's node.** The pulse-protocol
  monitor (`parec -d <sink>.monitor`) records silence under pipewire-pulse
  1.6.2 (verified: even a 100%-volume test tone captures zero) — use the
  pipewire-native capture instead: resolve the sink's graph node id
  (`pw-dump | grep -A5 gdunit_capture`, node id 121-class row) and
  `pw-record --target <node-id> /tmp/opencode/<name>.wav`, start before the
  run and stop after (`kill`).
- **Calibration at review time.** The monitor path attenuates ~25 dB on the
  pulse-protocol null sink (a pushed −4.3 dBFS tone records ≈ −29.3 dBFS;
  exact offset varies by graph). For absolute levels, capture a 200 ms
  reference tone (`pacat --device <sink>`) at the capture's start and derive
  the offset from it; relative shape/duration reads directly from the file
  (16-bit WAV; python wave reads it — snap-sandboxed ffmpeg cannot read
  /tmp).
- **Scope discipline.** The manual rig is the mandatory per-session audio
  route for Xvfb-hosted engine/launcher sessions (per the capture mandate
  at this section's head — never a review-conditional step); the runner's
  own route is committed (issue #60 owns
  `scripts/run-tests.sh`'s rig — runner runs need no manual step), and any
  new harness-side capture route beyond it rides the owning ticket's work,
  never an untracked side path. The #53 known-limitation framing is gone
  from this file: that record's fix landed and the runner bullet above
  describes the current state.

### Godot file authoring mandate (#31, 2026-12-03)

- **gdmcp exclusivity.** The `gdmcp` CLI (`.tools/gdmcp/bin/gdmcp`) is the
  ONLY permitted route for editing and authoring Godot source files, scenes,
  resources, and engine-project assets (`.gd`, `.tscn`, `.tres`, `.import`,
  and the project's other engine-owned files under `mukunum-akisuwok-mayuk/`).
  Agent sessions must not create or modify engine files through any other
  route; if the CLI is unavailable, the state is blocked — route through
  `bash scripts/provision-godot.sh` (with `./launch.sh` giving the editor the
  `godot_mcp` plugin the CLI connects to), never around it.
- **`.uid` tracking.** Godot `.uid` sidecar files (`.gd.uid`, `.tscn.uid`,
  and the like) are tracked whenever they are autogenerated or updated: a
  session whose work triggers uid generation or change commits the `.uid`
  payload with that same work — never left untracked, never ignored.
- **Edit verification (2026-12-07, the #46 ninepatch cycle).** Whenever
  updating code through any authoring route, the ACTUAL compile and runtime
  errors are reviewed — the tool call's success flag is never the evidence.
  gdmcp's editor-script tool reports a runtime-aborted body as
  `success: true` with an empty output array, and its compile path folds
  the underlying parse error into a generic failure string (the console
  carries the real one), so every authoring batch verifies against its
  returned output — an expected-output call coming back empty is a failed
  call: diagnose before any save — and the engine console (`debug logs`,
  or the launch log) is checked for compile and runtime errors after each
  batch.
- **Theme-item name liveness (2026-12-07, the #46 disabled-ink cycle).** A
  theme item name is verified against the engine's own reader set before any
  theme edit or probe trusts it: 3.x-named items (`font_color_disabled`,
  `font_color_hover`, `font_color_pressed`, `font_color_focus`) are dead rows
  in 4.x — the renderer reads the renamed items (`font_disabled_color`,
  `font_hover_color`, `font_pressed_color`, `font_focus_color`), falls through
  to engine defaults when they are absent, and nothing errors anywhere. A
  `get_theme_*`/`get_color` probe using a dead name self-confirms whenever the
  theme carries that row (it reads the stored item, not the widget's
  rendering), so item liveness is verified by querying
  `ThemeDB.get_default_theme()` in the live engine for the item's presence in
  the reader set, and by the rendered pixels — a probe's returned value for a
  name whose liveness is unverified is never render evidence.
