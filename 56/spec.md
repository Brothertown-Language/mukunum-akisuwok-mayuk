# [SPEC] launch.sh default must not spawn an OpenCode client; env-var opt-in + in-session nesting guard

## 1. Intent and Executive Summary

**Problem Statement.** The committed engine launcher (`launch.sh`, issue #9's design) launches an OpenCode client in its **default** flow: its bundled-launch decision points (`opencode "${FORWARD_ARGS[@]}"` at the adoptions line and at the end of the script) run whenever no `--editor-only`/`--no-opencode` flag is passed — meaning a bare `./launch.sh`, the invocation shape the engine tooling contract presents, always spawns an OpenCode client as the launcher's second stage. When that default shape runs from inside an already-active agent session (the regular case for engine work: gdmcp needs the launcher's `godot_mcp` host), the launcher spawns a nested OpenCode instance — observed 2026-12-08 during the #53 cycle: the session ran `./launch.sh` bare, and an `opencode serve` tree (launcher → `opencode` → `opencode serve` → its MCP children) stood up inside the session and kept running ~64 minutes after the launcher's own target — the Godot editor — had been torn down, because the launcher's lifetime is bound to the `opencode` child, not the editor process. The `--editor-only`/`--no-opencode` flags cover this case, but nothing guards it by default.

**Root Cause / Motivation.** The issue #9 design carried the bundled OpenCode launch as the launcher's whole point ("co-process launcher … starts the Godot editor … then OpenCode"), written for the top-level boot flow where the launcher is invoked by a human or a script with no session already in flight. The #47-era launcher-defect amendments added the editor-only flags for agent-session use, but the default remained the client-launch path, so the guard is opt-in and the failure class — an agent session forgetting the flag — is the default outcome, not the exception. The launcher's trap covers only its own engine PID (correct in scope), so the nested client it spawns is exactly the part its own cleanup never reaches. It must be solved now: the engine tooling contract routes every engine-authoring session through this launcher, and each session that runs it bare pays the nested-instance cost (redundant process tree, MCP-server contention risk across two OpenCode instances, and an orphaned tree whenever the cleanup teardown order misses the child the launcher waits on).

**Approach Chosen.** Default inversion at the bundled-launch decision point, with two gates: (a) the bundled `opencode` launch happens only when the explicit `MAA_LAUNCH_OPENCODE=1` environment opt-in is set; and (b) even opted in, the launch is suppressed when the launcher's environment carries the OpenCode session markers (`OPENCODE=1`, `OPENCODE_SESSION_ID`) — the launcher states the suppression with a one-line reason. `--editor-only` and `--no-opencode` keep their meaning (they suppress the launch in every mode); forwarded-argument flows — the launcher's documented "any other argument is forwarded to opencode" — keep working under the opt-in, but no longer imply the launch on their own (the default of forwarding-without-launching replaces forwarding-plus-launching). The engine rig (Xvfb default, `LAUNCH_DISPLAY=live` opt-out, editor adoption, the `:9080` MCP port health-check, the EXIT/INT/TERM trap) stands unchanged; the trap's scope question (the engine PID only) is unchanged by this record — see Not Included.

**Alternatives Considered & Why Discarded.**
- *Env-check only, default unchanged* (launch always attempted, suppressed merely when nested) — discarded against the developer's statement: the explicit form ("the default should *NOT* launch opencode") names the default itself, not just the nesting; an always-attempted launch would still spawn a client for every non-agent boot unless the caller opted in, which is the outcome the statement rejects.
- *Remove the bundled OpenCode launch entirely* — discarded: the launcher's standalone boot flow (human starting the environment from a shell with no session running) is a real use the #9 design serves; removing it narrows the tool beyond the stated problem.
- *Hardcode the suppression to a fixed process-detection (pgrep for opencode)* — discarded for the same intent-decidability reason the deck applies to session state: env markers are the platform's own session signal (live-verified 2026-12-08), cheaper and correct; process-name detection is ambiguous across desktop instances of the client.
- *Fixing the orphan tree by teaching the launcher to track and kill its opencode child in the trap* — discarded as the wrong layer for this record: it papers over the unnecessary spawn while keeping it; the spec's exclusion of trap-scope work keeps the launcher's cleanup contract stable and the spawn class itself is what R-1..R-3 remove.

**Key Design Decisions.** The opt-in is an environment variable (not a third flag) because the launcher's flag surface is flag-parsing only — `for arg; case` — and an env var composes with both invocation shapes without parsing changes; the variable sits in the launcher's own namespace (`MAA_` prefix, matching the repo's conventions for launcher env like `LAUNCH_DISPLAY`/`XVFB_RES`). The nesting guard keys on the session markers the platform exports to every session child — `OPENCODE=1` and `OPENCODE_SESSION_ID` (both live-verified 2026-12-08 in this workspace; `OPENCODE_CLIENT varies by client type and is not depended on) — with `OPENCODE_SESSION_ID` as the primary and `OPENCODE=1` as the fallback, so a session without a session-id surface still suppresses. A suppressed launch is a stated, clean no-op: the launcher prints one line naming the guard and the escape hatch (set `--editor-only` semantics are already present; the line names the env and the reason). The suppression applies equally to the adoption-path decision point and the main-line decision point — the same gate evaluates both (`launch_opencode` helper), so an adopted-editor run obeys the same rules.

**User Intent / Original Prompt.** Developer statements, dated 2026-12-08, this session: "the default should *NOT* launch opencode or it needs to have env var checks to ensure it isn't running under opencode already" — the stated desired end state for the launcher's default; the preceding session context named the defect's shape ("why are you spawning opencode from inside an opencode session?" after the observed orphaned tree) and the disposition request "file a fix spec and then report and halt". The observed failure this derives from: the 2026-12-08 #53-cycle engine work, `./launch.sh` bare, spawning an `opencode serve` + MCP tree that persisted ~1 hour after the editor teardown — root-caused to the launcher's default flow waiting on the `opencode` child (this record's Problem Statement).

## 2. Not Included

- **The launcher's trap scope** — the EXIT/INT/TERM trap continues to own the engine PID only. Teaching the trap to track and kill a launched `opencode` child is cleanup-layer work that this record does not undertake; with the default no longer spawning the client (R-1) and the opt-in suppressing itself in-session (R-3), the spawn class this incident surfaced is removed at its source, and the residue the trap cannot reach is bounded to the deliberately opted-in standalone boot.
- **`scripts/run-tests.sh`, the gdmcp CLI, the Godot MCP plugin, `docs/godotengine-directory.md`'s contracts** — no engine-rig or tooling change; the launcher's second stage is the object.
- **The AGENTS.md tooling sections' launcher bullet** — the bullet's documented route (`./launch.sh`, the editor launcher) stays accurate; only the launcher's arg documentation and any new flag/env naming ride R-4's unchanged contract. If the implementation's wording surfaces a doc row that becomes false, the repo's same-change documentation mandate governs it then — this spec names no doc requirement, because the bullet does not document the default.
- **openCode client behavior itself** — the nested-instance problem's other half (an `opencode serve` reaped by nobody) is the platform's, not the launcher's, beyond this record's suppression of the spawn.

## 3. Requirements

- **R-1.** The launcher's default invocation (no arguments, no flags, no opt-in) SHALL start the engine rig only — no OpenCode client is launched: the bundled `opencode` launch is removed from the default path at both decision points (the adoption path and the end-of-script path).
- **R-2.** The bundled OpenCode launch SHALL remain available through an explicit opt-in: `MAA_LAUNCH_OPENCODE=1` in the launcher's environment restores the launch, with forwarded arguments passed to the launched client as today.
- **R-3.** The opt-in SHALL be suppressed when the launcher detects it runs inside an OpenCode session — the launch gate checks `OPENCODE_SESSION_ID` (primary) and `OPENCODE=1` (fallback) in the launcher's environment; a suppressed launch SHALL print a one-line reason naming the guard and the escape hatch, and the engine rig proceeds unaffected.
- **R-4.** Every other delivered surface of the launcher SHALL stand unchanged: `--editor-only`/`--no-opencode` handling, argument forwarding, the Xvfb default and `LAUNCH_DISPLAY=live` opt-out, editor adoption, the `:9080` MCP port health-check and report, and `trap cleanup EXIT INT TERM`.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | A bare `./launch.sh` boots the engine rig and launches no OpenCode client | behavioral | run `./launch.sh` (no args; engine absent so the boot path, not the adoption path, runs) under its default Xvfb path: after the launcher reports the MCP service answering, `ps` over the launcher's process tree shows no `opencode`/`opencode serve` child; terminate the launcher via SIGTERM — the trap fires, the engine exits, `ps` shows no residual Godot or launcher |
| SC-2 | `MAA_LAUNCH_OPENCODE=1` outside a session restores the bundled launch | behavioral | run `./launch.sh` with `MAA_LAUNCH_OPENCODE=1` set and `OPENCODE`/`OPENCODE_SESSION_ID` unset (env-purified via `env -u`): an `opencode` child of the launcher appears; tear down (the client child is the launcher's foreground child — the launcher exits on the client's exit; the run asserts the child's presence mid-flight, then tears down) |
| SC-3 | The opt-in is suppressed inside an OpenCode session, with a stated reason and an unaffected engine rig | behavioral | run `MAA_LAUNCH_OPENCODE=1 OPENCODE=1 OPENCODE_SESSION_ID=ses_test ./launch.sh` (env set as the live marker is): no `opencode` child appears, the launcher's output carries the suppression reason line, and the Godot MCP service answers; tear down |
| SC-4 | The launcher's help/source documents the default, the opt-in, and the nesting guard | structural | grep of `launch.sh`'s comment/help block for the default statement (R-1 wording), the literal `MAA_LAUNCH_OPENCODE`, and the marker-variable names (`OPENCODE_SESSION_ID`, `OPENCODE`) |
| SC-5 | All pre-existing delivered surfaces stand (R-4) | structural | grep of `launch.sh` for: `--editor-only`/`--no-opencode` handling, `LAUNCH_DISPLAY`, the adoption `pgrep` row, the `:9080` health-check, `trap cleanup EXIT INT TERM` — each present; a behavioral spot-check rides SC-1 (the MCP service answers on the default path) |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| mukunum-akisuwok-mayuk#9 (delivered) | The launcher's design this record amends — the bundled-launch contract and the trap pattern its source cites | satisfied (delivered on trunk) |
| mukunum-akisuwok-mayuk#43 (delivered) | The Xvfb default + `LAUNCH_DISPLAY` contract R-4 preserves; the launcher's help/source shape SC-4 reads | satisfied (delivered) |
| The OpenCode session env markers (`OPENCODE`, `OPENCODE_SESSION_ID`) | R-3's guard keys on them; the instrument fabricates them for SC-3 and the live values exist in-session | satisfied (live-verified 2026-12-08) |
| The engine provisioning (`scripts/provision-godot.sh` → `.godotengine/`, the MCP plugin) | SC-1..SC-3's runs need the vendored engine and the plugin answering on `:9080` | satisfied (present; verified this session's engine work) |

## 6. Traceability

| Requirement | Success criteria | Ground |
|---|---|---|
| R-1 | SC-1, SC-4 | The default's no-launch rule is the record's core statement (developer directive); SC-1 observes it on the live path, SC-4 on the documented surface |
| R-2 | SC-2, SC-4 | The opt-in restores the standalone boot the #9 design serves; SC-2 runs it, SC-4 documents it |
| R-3 | SC-3, SC-4 | The in-session suppression with a stated reason; SC-3 runs it with the fabricated markers, SC-4 documents the keys |
| R-4 | SC-5 (and SC-1's MCP-service ride) | The preservation surface — every pre-existing contract listed and grep-verified |

Every SC traces to a requirement: SC-1 → R-1, R-4; SC-2 → R-2; SC-3 → R-3; SC-4 → R-1, R-2, R-3; SC-5 → R-4. No orphans in either direction; both statements of the developer directive (the default and the env check) are covered by criteria.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `launch.sh` | code | the repo root @ trunk tip `4c5442b` (`48deec3`-family lineage; the launcher last amended in the #47-era session per its own header) | read live 2026-12-08 — the bundled-launch decision points (lines 58-59, 119), the FLAGS loop, the Xvfb block, the trap; the default's client launch verified in source |
| The OpenCode session environment | runtime data | this session's environment (`printenv`) | live check 2026-12-08 — `OPENCODE=1`, `OPENCODE_SESSION_ID`, `OPENCODE_CLIENT=desktop` present in session children; the marker facts the R-3 guard and SC-3's fabrication rest on |
| `AGENTS.md` (root) — Engine tooling section | docs | repository root | read live 2026-12-08 — the launcher bullet routing engine work through `./launch.sh` (the caller shape whose default is the defect) |
| The 2026-12-08 orphaned-tree observation | executed evidence | this session's record (chat + the process tables above) | observed 2026-12-08 — the `launch.sh` → `opencode` → `opencode serve` ×N tree surviving the editor teardown (~64 min at kill) |

## 8. Cost Frame

- **SC-1** — one controlled launcher run (engine boot under Xvfb, tens of seconds) per implementation cycle. Skipping it leaves the record's core behavioral claim unobserved and the default's change unverifiable at runtime.
- **SC-2** — one run with a purified env. Skipping it leaves the only preserved route to the standalone boot unverifiable — the opt-in could name the wrong variable and pass every grep.
- **SC-3** — one run inside the session's own env. Skipping it leaves the suppression unobserved — the guard could name a marker the platform never exports and appear "working" only because the test env lacked it.
- **SC-4** — greps, seconds. Skipping it leaves the launcher's own header documenting a removed default.
- **SC-5** — greps plus SC-1's run. Skipping it lets the launch-avoidance edit erode the contracts its own file already delivers (adoption, health-check, trap).

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Forwarded arguments with no opt-in (the old "any other argument is forwarded" flow — e.g. `./launch.sh run`) | The launcher starts the engine rig and does NOT launch a client; a stated note names the opt-in for callers who still want the forwarded flow | R-1's gate governs both decision points; note line, not an error |
| The opt-in set AND the session markers present, in the adoption path (editor already running for the project) | Same suppression: no client, the adoption continues (the "already running" message proceeds as today) | The gate is one helper evaluated by both decision points |
| The launcher invoked under a non-OpenCode agent shell (e.g. plain CI, no markers) | No opt-in → engine-only (the new default, unconditional); opt-in → the launch proceeds (no markers to suppress on) | R-1/R-2 gate order |
| The opt-in variable set to a value other than `1` | Treated as unset: the opt-in is the literal `=1` case — the launcher does not launch; the reason line names the expected form | R-2's stated opt-in spelling; the gate reads the variable, not its presence |
| The session markers present with the opt-in unset | Engine-only (the default), no suppression line — the suppression reason is specific to an opted-in-but-suppressed run | R-3's suppression scope is the opt-in path |
| The launcher tears down (trap fires) during an opted-in client's lifetime | The engine PID exits (today's trap, unchanged); the client child's lifecycle is the launcher's foreground wait under the terminal flow — the launcher exits when the child exits; no new trap machinery | Not Included — the trap scope stays; R-1/R-3 bound the spawned class to the standalone boot |

## 10. Completion gate

Every success criterion — SC-1 through SC-5 — passes before this record's deliverable is complete; partial implementation is not permitted. The deliverable is the one-file launcher change plus the executed evidence this spec's instruments name; any remaining finding routes to a filed fix, never to a weakened instrument.
