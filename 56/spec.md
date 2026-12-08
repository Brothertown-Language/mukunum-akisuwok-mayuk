# [SPEC] launch.sh fences the bundled OpenCode launch on OpenCode's session env vars

## 1. Intent and Executive Summary

**Problem Statement.** The committed engine launcher (`launch.sh`, issue #9's design) launches an OpenCode client in its **default** flow: its bundled-launch decision points (`opencode "${FORWARD_ARGS[@]}"` at the adoption path and at the end of the script) run whenever no `--editor-only`/`--no-opencode` flag is passed — meaning a bare `./launch.sh`, the invocation shape the engine tooling contract presents, always spawns an OpenCode client as the launcher's second stage. When that default shape runs from inside an already-active agent session (the regular case for engine work: gdmcp needs the launcher's `godot_mcp` host), the launcher spawns a nested OpenCode instance — observed 2026-12-08 during the #53 cycle: the session ran `./launch.sh` bare, and an `opencode serve` tree (launcher → `opencode` → `opencode serve` → its MCP children) stood up inside the session and kept running ~64 minutes after the launcher's own target — the Godot editor — had been torn down, because the launcher's lifetime is bound to the `opencode` child, not the editor process.

**Root Cause / Motivation.** The issue #9 design carried the bundled OpenCode launch as the launcher's whole point ("co-process launcher … starts the Godot editor … then OpenCode"), written for the top-level boot flow where the launcher is invoked with no session already in flight. The #47-era launcher-defect amendments added the editor-only flags for agent-session use, but the guard is opt-in and the failure class — an agent session running the launcher bare — is the default outcome, not the exception. The launcher's trap covers only its own engine PID (correct in scope), so the nested client it spawns is exactly the part its own cleanup never reaches. It must be solved now: the engine tooling contract routes every engine-authoring session through this launcher, and each session that runs it bare pays the nested-instance cost.

**Approach Chosen.** An environment fence using the env vars OpenCode itself sets: the launcher's bundled-launch gate checks the OpenCode session markers (`OPENCODE_SESSION_ID` primary, `OPENCODE=1` fallback) in its own environment and suppresses the client launch when they are present, printing a one-line stated reason. Outside a session — where no OpenCode env vars exist — the launcher's default flow is exactly today's: the engine rig plus the bundled OpenCode client, the #9 standalone boot, unchanged. No new environment knobs, flags, or launcher-facing variables are introduced; the platform's own session env is the sole fence surface — the variable the platform already exports to every session child is the check that stops the nested spawn, and the absence of it (the standalone boot) is the only condition under which the bundled launch survives.

**Alternatives Considered & Why Discarded.**
- *A launcher-namespace opt-in env (e.g. `MAA_LAUNCH_OPENCODE=1`) carrying the launch gate with the session guard as a second check* — discarded on the developer's directive (2026-12-08): "opencode sets env vars, use them to fence, not manual knobs that are never used" — an agent-session caller never sets a launcher-namespace knob (agent sessions don't adjust launcher env mid-contract), so the knob adds surface while the real fence — the session markers — already exists in the environment.
- *Default inversion: the bundled launch removed from the default entirely, restored only by an opt-in* — discarded on the same directive: the fenced-env reading is the developer's chosen form ("or it needs to have env var checks"); the #9 standalone boot keeps working with zero new knobs, which the opt-in design would have made conditional on a variable nobody sets.
- *Process-name detection (pgrep for opencode)* — discarded: ambiguous across desktop client instances; the env markers are the platform's own session signal, live-verified (2026-12-08) in every session child.
- *Fixing the orphan tree by extending the trap to the opencode child* — discarded as the wrong layer: it papers over the nested spawn while keeping it; this spec's exclusion of trap-scope work keeps the launcher's cleanup contract stable.

**Key Design Decisions.** The fence is evaluated by one helper both bundled-launch decision points call (the adoption path and the end-of-script path), so an adopted-editor run obeys the same rule as a fresh boot. `OPENCODE_SESSION_ID` is the primary marker and `OPENCODE=1` the fallback — both live-verified 2026-12-08 in this workspace's session children (`OPENCODE` / `OPENCODE_CLIENT` also exist; `OPENCODE_CLIENT` varies by client type and is not depended on, and `OPENCODE_SESSION_ID` alone would miss a session surface without a session-id env — the fallback covers it). A suppressed launch is a stated, clean no-op: one printed line naming the fence and the platform marker that triggered it, after which the engine rig proceeds (and any forwarded arguments are reported as unusable without the client, so the caller's intent is not silently dropped). The `--editor-only`/`--no-opencode` flags keep their role — the explicit manual suppression — with the fence as the automatic layer; neither depends on the other.

**User Intent / Original Prompt.** Developer statements, dated 2026-12-08, this session: "the default should *NOT* launch opencode or it needs to have env var checks to ensure it isn't running under opencode already" — the stated desired end state for the launcher's default; and, correcting the first revision's opt-in shape: "opencode sets env vars, use them to fence, not manual knobs that are never used" — the fence surface is the platform's session env, not launcher-facing custom env. The observed failure both derive from: the 2026-12-08 #53-cycle engine work, `./launch.sh` bare inside the session, spawning an `opencode serve` + MCP tree that persisted ~1 hour after the editor teardown. Disposition request: "file a fix spec and then report and halt".

## 2. Not Included

- **The launcher's client-kill machinery** — the trap learns no client PID and the launcher's cleanup never targets a spawned OpenCode client: the standalone boot's client is the launcher's foreground child (the launcher's exit follows its exit, as delivered) and the fenced run spawns no client at all. The 2026-12-08 teardown discovery (the SIGTERM run of this record's cycle: the trap's wrapper kill left the engine and its Xvfb server orphaned-alive — the xvfb-run wrapper does not forward TERM to its children) produced one targeted correction, in scope: the cleanup reaches the engine through the wrapper (the wrapper's direct children — the engine and its Xvfb server — are terminated before the wrapper is), the engine-kill scope unchanged. Teaching the trap to kill any client remains excluded.
- **`scripts/run-tests.sh`, the gdmcp CLI, the Godot MCP plugin, `docs/godotengine-directory.md`'s contracts** — no engine-rig or tooling change; the launcher's second stage is the object.
- **New launcher-facing env knobs or flags** — the developer's directive rejects manual knobs; this record introduces none. If a future need names one, it files its own record.
- **openCode client behavior itself** — the platform's session env is consumed as-is; no client-side change, no new contract with the client.

## 3. Requirements

- **R-1.** The launcher's bundled OpenCode launch SHALL be fenced on the OpenCode session env: when the launcher's environment carries `OPENCODE_SESSION_ID` or `OPENCODE` (the platform's session markers), the client launch is suppressed at both decision points (the adoption path and the end-of-script path) with a one-line stated reason, and the engine rig proceeds unaffected.
- **R-2.** Outside an OpenCode session — neither marker present — the launcher's default flow SHALL stand as delivered: engine rig plus the bundled OpenCode client (the #9 co-process boot), with no new launcher-facing env knobs or flags introduced by this change.
- **R-3.** Every other delivered surface of the launcher SHALL stand with the record's one targeted correction: `--editor-only`/`--no-opencode` handling, argument forwarding within the fenced rules (a fenced run reports its forwarded arguments as unusable rather than launching a client for them), the Xvfb default and `LAUNCH_DISPLAY=live` opt-out, editor adoption, the `:9080` MCP port health-check and report, and `trap cleanup EXIT INT TERM` — the trap's cleanup amended only to reach the engine through the xvfb-run wrapper (the wrapper's direct children terminated before the wrapper is killed; no client-kill machinery, no new trap surface beyond the child-termination rows).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | A bare `./launch.sh` inside a session boots the engine rig and launches no OpenCode client | behavioral | run `./launch.sh` with the platform's live session markers present (no flags): after the launcher reports the MCP service answering, `ps` over the launcher's process tree shows no `opencode`/`opencode serve` child; the launcher's output carries the fence's stated reason; SIGTERM teardown — the trap fires, no residual Godot or launcher |
| SC-2 | Outside a session, the bundled launch proceeds as delivered | behavioral | run `./launch.sh` with the session markers unset (env-purified `env -u OPENCODE -u OPENCODE_SESSION_ID`): an `opencode` child of the launcher appears (the client is the launcher's foreground child — assert its presence mid-flight, then tear down) |
| SC-3 | The fence keys on the platform's markers, not launcher-namespace knobs | structural | grep of `launch.sh` for `OPENCODE_SESSION_ID` and `OPENCODE` (the marker checks, present at the launch gate); grep for the absence of any new launcher-namespace gate variable (no row matching `MAA_LAUNCH` in a gate role) |
| SC-4 | All pre-existing delivered surfaces stand (R-3) | structural | grep of `launch.sh` for: `--editor-only`/`--no-opencode` handling, `LAUNCH_DISPLAY`, the adoption `pgrep` row, the `:9080` health-check, `trap cleanup EXIT INT TERM` — each present; the trap's cleanup carries the wrapper-child termination rows (the engine reached through the wrapper — no client-kill row); SC-1's run covers the MCP-service answer on the live path |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| mukunum-akisuwok-mayuk#9 (delivered) | The launcher's design this record amends — the bundled-launch contract and the trap pattern its source cites; its standalone-boot use R-2 preserves | satisfied (delivered on trunk) |
| mukunum-akisuwok-mayuk#43 (delivered) | The Xvfb default + `LAUNCH_DISPLAY` contract R-3 preserves; the launcher's source shape SC-4 reads | satisfied (delivered) |
| The OpenCode session env markers (`OPENCODE`, `OPENCODE_SESSION_ID`) | R-1's fence keys on them; the live values exist in every session child | satisfied (live-verified 2026-12-08) |
| The engine provisioning (`scripts/provision-godot.sh` → `.godotengine/`, the MCP plugin) | SC-1/SC-2's runs need the vendored engine and the plugin answering on `:9080` | satisfied (present; exercised this session's engine work) |

## 6. Traceability

| Requirement | Success criteria | Ground |
|---|---|---|
| R-1 | SC-1, SC-3 | The in-session fence is the record's core statement (the developer's env-check directive); SC-1 observes it on the live path, SC-3 verifies the fence's keyed surface |
| R-2 | SC-2, SC-3 | The standalone boot preserved and the no-knobs rule (the developer's second directive sentence) — SC-2 runs the unfenced default, SC-3 asserts the knob surface stayed empty |
| R-3 | SC-4, SC-3 (and SC-1's MCP-service ride + teardown clause) | The preservation surface — every pre-existing contract listed and grep-verified, the one targeted correction (the wrapper reach) carried by SC-4's trap rows and SC-1's executed teardown |

Every SC traces to a requirement: SC-1 → R-1, R-3; SC-2 → R-2; SC-3 → R-1, R-2; SC-4 → R-3. No orphans in either direction; both sentences of the developer's directive — the fence mechanism and the no-manual-knobs constraint — carry criteria.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| `launch.sh` | code | the repo root @ trunk tip `4c5442b` | read live 2026-12-08 — the bundled-launch decision points (lines 59, 119), the flags loop, the Xvfb block, the trap; the default's client launch verified in source |
| The OpenCode session environment | runtime data | this session's environment (`printenv`) | live check 2026-12-08 — `OPENCODE=1`, `OPENCODE_SESSION_ID`, `OPENCODE_CLIENT=desktop` present in session children; the marker facts the fence and SC-3 rest on (`OPENCODE_CLIENT` not depended on — it varies by client type) |
| `AGENTS.md` (root) — Engine tooling section | docs | repository root | read live 2026-12-08 — the launcher bullet routing engine work through `./launch.sh` (the caller shape whose in-session run is the defect) |
| The 2026-12-08 orphaned-tree observation | executed evidence | this session's record | observed 2026-12-08 — the `launch.sh` → `opencode` → `opencode serve` ×N tree surviving the editor teardown (~64 min at kill) |
| The 2026-12-08 SIGTERM teardown evidence (the wrapper-indirection discovery) | executed evidence | this record's cycle — the item-2 run: the launcher TERM'd, the xvfb-run wrapper dead, the engine + its Xvfb server orphaned-alive (ppid 1) before the correction; the prior session's orphaned Xvfb `:99` — the same class | observed live 2026-12-08 (this session's runs) — the R-3 amendment's and SC-1's teardown clause's ground |

## 8. Cost Frame

- **SC-1** — one controlled launcher run in-session (engine boot under Xvfb, tens of seconds) per implementation cycle. Skipping it leaves the record's core behavioral claim unobserved: the fence could key on a marker the live session never carries and pass only the structural greps.
- **SC-2** — one run with a purified env. Skipping it leaves the standalone boot — the #9 use the fence must not kill — unverified: an over-broad gate would pass SC-1 while breaking every standalone boot.
- **SC-3** — greps, seconds. Skipping it leaves the fence's mechanism unasserted: a MAA_-namespace knob could slip back in without any behavioral instrument noticing.
- **SC-4** — greps plus SC-1's run. Skipping it lets the fence edit erode the contracts its own file already delivers (adoption, health-check, trap).

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Forwarded arguments inside a session (the fenced run carrying e.g. `run`) | The client launch is suppressed and the launcher states the fence reason; the forwarded arguments are reported as unusable (never silently dropped, never launching a client) | R-3's fenced-forwarding rule; the reason line carries both facts |
| The launcher in the adoption path (editor already running) inside a session | The fence suppresses and the adoption continues (the "already running" message proceeds as today, no client) | The gate is one helper evaluated by both decision points; the adoption path is not exempt |
| The launcher outside a session with the flags (`--editor-only`) | The client launch is suppressed by the flag exactly as delivered — the fence and the flag are independent layers, the flag needs no fence state | R-3's unchanged flag handling; no interaction is required |
| `OPENCODE_SESSION_ID` absent but `OPENCODE=1` present | Suppressed (the fallback marker) — a session surface without a session-id env still fences | R-1's fallback: the check is either-marker |
| A non-OpenCode agent shell (plain CI, desktop launcher, no markers) | The bundled launch proceeds (the unfenced default) — the #9 standalone boot; the fence never touches a markerless environment | R-1's scope is the session markers only |
| The launcher tears down (trap fires) while the bundled client runs | The engine PID exits (today's trap, unchanged); the client is the launcher's foreground child and the launcher's exit follows its exit — no new trap machinery | Not Included — the trap scope stays; R-1 bounds the fenced class only |
| The launcher tears down (SIGTERM to the launcher's PID — not a terminal group signal) | The trap's cleanup reaches the engine through the xvfb-run wrapper: the wrapper's direct children (the engine, its Xvfb server) are terminated before the wrapper is — no orphaned editor or server survives the teardown; the client-kill boundary holds (no client PID is ever in the trap's set) | R-3's targeted correction; SC-1's teardown clause; the 2026-12-08 live evidence (the SIGTERM run: wrapper gone, engine + server orphaned-alive before the correction; the prior session's orphaned Xvfb `:99` residue — the same failure class) |
| A teardown arrives after the wrapper already died (the wrapper crashed mid-boot) | The recorded wrapper PID is dead; the child sweep's guard (the alive check) skips — the delivered contract's limitation stands (the launcher never owned a re-attributable handle); no new machinery | The re-evaluation's reasoned no-amendment verdict on this corner (attribution-unsafe sweeps — engine-by-path matching could kill another session's editor — never enter the trap) |

## 10. Completion gate

Every success criterion — SC-1 through SC-4 — passes before this record's deliverable is complete; partial implementation is not permitted. The deliverable is the one-file launcher change plus the executed evidence this spec's instruments name; any remaining finding routes to a filed fix, never to a weakened instrument.
