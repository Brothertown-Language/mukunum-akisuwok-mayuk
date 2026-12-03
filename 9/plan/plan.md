# [PLAN] #9 — Godot engine launcher + godot_mcp plugin integration (part of #2)

## Goal

Add the co-process launcher (`launch.sh`, engine-first with EXIT/INT/TERM trap cleanup) and vendor + wire the `godot_mcp` (Godot MCP Native v1.0.8) plugin into `mukunum-akisuwok-mayuk/`, recording the plugin's security configuration with rationale in `docs/godotengine-directory.md` — per `.issues/9/spec.md` (R-1/R-2/R-3 → SC-1/SC-2/SC-3).

## Execution surface

- Repo: `mukunum-akisuwok-mayuk` (workspace root; no registered submodules).
- Files: `launch.sh` (new, repo root — sibling-shape reference); vendored tree `mukunum-akisuwok-mayuk/addons/godot_mcp/` (new); `mukunum-akisuwok-mayuk/project.godot` (wiring edit: autoload + enabled entry); `docs/godotengine-directory.md` (append plugin-security section).
- Vendor source (read-only reference, reviewed live 2026-12-02): `/home/muksihs/git/catacomb-paws/my-game/addons/godot_mcp/` — v1.0.8 confirmed in its `plugin.cfg` (same version the spec pins). Inputs, never edits.
- Binary (provided, #8): `.godotengine/Godot_v4.7-stable_linux.x86_64` present; gdmcp CLI at `.tools/gdmcp/bin/gdmcp`.
- No build framework declared; verification runs the deliverables' own instruments (grep set, launch/exit cycle, doc read).

## Verified facts stated once (input to items)

- Engine invocation contract: `--path <repo>/mukunum-akisuwok-mayuk` (SC-1 pgrep instrument reads args).
- Sibling `launch.sh` pattern (read live 2026-12-02): spawn engine `&`, capture PID, health gate (`kill -0` after sleep), trap `kill $GODOT_PID` on EXIT INT TERM, then run `opencode`. Amendment over the reference: set the trap **before** any failure-path exit so the PID is owned from spawn — the sibling's trap is set only after the health gate, so a failed health gate leaves a live engine PID un-trapped; spec edge-case 2 (abnormal exit cleanup) requires owning it.
- Upstream install procedure (plugin README, vendored copy): copy `addons/godot_mcp` into the project's `addons/`, enable in Project Settings; the reviewed sibling project carries `MCPRuntimeProbe="*uid://bsg12huaf1u5i"` (the editor-rewritten UID form of `runtime/mcp_runtime_probe.gd`).
- **Implementation amendment (2026-12-02, blocker re-evaluation):** the UID autoload form fails on an unimported project — Godot 4.7 cannot resolve `uid://bsg12huaf1u5i` before the editor's first import builds the UID registry (observed in the Item 4 cycle: `Unrecognized UID`, autoload failed to load). Item 2's GREEN uses the path form the sibling entry aliases, `MCPRuntimeProbe="*res://addons/godot_mcp/runtime/mcp_runtime_probe.gd"` — same autoload, resolved without the `.godot/` cache; SC-2's instrument (autoload contains `MCPRuntimeProbe`) is unchanged.
- Plugin `plugin.cfg` `[mcp]` security block (v1.0.8 as-reviewed): `auto_start=true`, `log_level=3`, `security_level=1`, `rate_limit=100`.
- Our `project.godot` (post-#4): `[autoload]` carries the four maaacks template entries only; `editor_plugins/enabled` carries only `res://addons/maaacks_game_template/plugin.cfg`.

## Dependency order

Items 1 → 2 → 3 → 4. Item 4's behavioral cycle runs against the wired plugin (Items 1–2 complete) with the record present (Item 3).

## Verification summary

- Tiers: regression for all items (mark-on-creation); no authored test files — scratch observation from the Item 4 cycle is `ephemeral` and stays out of test files; the cycle's own output is the behavioral evidence (consuming-repo sanctioned instrument class — the deliverable lives here, no `tests-v2` harness machinery imported).
- Items 1–3 (structural): grep/read instruments run per item at cycle time against the changed tree (RED-confirmed failing first).
- Item 4 (behavioral): the stated SC-1 launch→observe→exit→pgrep-empty cycle runs at cycle time for the RED/GREEN evidence and again at suite-green/PR-check against the final committed tree.

## Items

### Item 1 — vendor the godot_mcp addon (SC-2, content half) — tier: regression; instrument class: structural

- Deliverable: `mukunum-akisuwok-mayuk/addons/godot_mcp/` — full vendored copy of the reviewed sibling's addon directory, as-is (v1.0.8; `plugin.cfg`, `runtime/`, `tools/`, `ui/`, `translations/`, docs, icons).
- RED: directory absent — `test -f .../addons/godot_mcp/plugin.cfg` fails.
- GREEN: copy from the read-only sibling reference; no content edits.
- Instrument: SC-2 grep — `plugin.cfg` present under `mukunum-akisuwok-mayuk/addons/godot_mcp/`; version line reports 1.0.8.

### Item 2 — project wiring (SC-2, wiring half) — tier: regression; instrument class: structural

- Deliverable: `mukunum-akisuwok-mayuk/project.godot` — `MCPRuntimeProbe="*uid://bsg12huaf1u5i"` added to `[autoload]`, `MCPRuntimeProbe` listed first per sibling ordering; `res://addons/godot_mcp/plugin.cfg` joined into `editor_plugins/enabled`.
- RED: greps fail on absent autoload entry / enabled entry.
- GREEN: apply the edit.
- Instrument: SC-2 grep set — autoload contains `MCPRuntimeProbe`; `enabled` contains `godot_mcp`.

### Item 3 — security-config record (SC-3) — tier: regression; instrument class: structural

- Deliverable: `docs/godotengine-directory.md` — new "godot_mcp plugin security configuration" section recording `auto_start`, `security_level`, `rate_limit` with rationale (single-user desktop, HTTP transport on loopback for the gdmcp CLI path, per the spec's R-3 seam and the #8 doc's stated ownership carve-out at its tail).
- RED: grep fails on absent doc section.
- GREEN: append the section.
- Instrument: SC-3 read — doc carries the three keys and rationale.

### Item 4 — launcher script + live cycle (SC-1) — tier: regression; instrument class: behavioral (consuming-repo sanctioned route)

- Deliverable: `launch.sh` at repo root — missing-project/missing-binary guards; spawn engine with `--path "$REPO_ROOT/mukunum-akisuwok-mayuk"`, capture PID, trap `kill $GODOT_PID` on EXIT INT TERM immediately after spawn; health gate; start `opencode` (foreground `opencode "$@"`).
- RED: script absent — pgrep-cycle precondition (launcher exists) fails.
- GREEN: write the script (trap set at capture time, per the amendment above).
- Instrument (SC-1 as written): launch → `pgrep -af 'Godot_v4.7-stable_linux'` lists a process whose args carry `--path <repo>/mukunum-akisuwok-mayuk` and an `opencode` process is observable → exit launcher → engine pgrep empty. Run scripted: headless-safe cycle driving the launcher under a backgrounded supervisor (opencode started detached for the probe is the observable), asserting all three steps' output.

## Traceability

| Item | SC | Requirement |
|---|---|---|
| 1 | SC-2 (content) | R-2 |
| 2 | SC-2 (wiring) | R-2 |
| 3 | SC-3 | R-3 |
| 4 | SC-1 | R-1 |
