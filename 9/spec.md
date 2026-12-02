# [SPEC] Godot engine launcher + godot_mcp plugin integration (part of #2)

## 1. Intent and Executive Summary

**Problem Statement.** The agent has no way to start/stop the Godot editor against the game project without orphaned engine processes, and no in-editor MCP control path wired into the project. These deliverables need the `mukunum-akisuwok-mayuk/` game project (#4) to exist — which is why they are separated from #2's provisioning parts, which need no game project.

**Root Cause / Motivation.** #2 originally carried the whole dev-environment concern as one spec; its dependency on #4 (game project baseline) blocked its entirely-#4-independent halves. The developer ordered the concerns split (2026-12-01); this part is the half whose verification instruments genuinely require `mukunum-akisuwok-mayuk/`.

**Approach Chosen.** Carry the game-project-facing subset of #2's reviewed toolset shape (sibling `catacomb-paws`, reviewed live 2026-11-30): a co-process launcher that starts the Godot editor against `mukunum-akisuwok-mayuk/`, then starts OpenCode, and traps EXIT/INT/TERM to kill its own engine PID (trap pattern from the reviewed `launch.sh`) so stop-start cycles never orphan an engine serving the MCP plugin; the `godot_mcp` (Godot MCP Native v1.0.8) plugin vendored in `mukunum-akisuwok-mayuk/addons/` with its `MCPRuntimeProbe` autoload wired and the plugin enabled; and the plugin's security configuration recorded with rationale in the environment doc #8 creates.

**Alternatives Considered & Why Discarded.**
- *opencode.jsonc `mcp.godot` remote-URL server entry* (`http://127.0.0.1:9080/mcp` as shipped in `catacomb-paws/opencode.jsonc`) — discarded on the developer's live finding (2026-11-30): "the opencode.jsonc mcp godot tool doesn't work well with the agent starting and stopping the godot engine. the godot plugin does work correctly with the matching cli tooling."
- *Remote-opencode MCP wiring with deny-toggled permissions (the sibling's per-agent `godot_*` allow/deny pattern)* — discarded: the deny/allow permission toggles re-route the same lifecycle-racing transport the finding rejected; they do not fix it.
- *Keep the whole environment as one spec (#2 unchanged)* — discarded on the developer's order ("this spec crosses concerns. revise and split.", 2026-12-01): bundling held the #4-independent deliverables hostage to #4.

**Key Design Decisions.**
1. Engine lifecycle is anchored to one owning process: the launcher starts the editor and kills its own engine PID on EXIT/INT/TERM (trap pattern from the reviewed `launch.sh`). Trade-off: the launcher serializes engine+opencode startup; it does not daemonize.
2. The launcher's engine invocation carries `--path <repo>/mukunum-akisuwok-mayuk` explicitly — the audit loop on #2 hardened the observation instrument to read it (round 2, 2026-11-30), and a wrong-project launch is the failure mode the instrument guards.
3. The plugin security configuration (`auto_start`, `security_level`, `rate_limit`) is recorded in the environment doc #8 owns rather than a doc of this part's own — one doc per environment, one seam recorded in the #2 umbrella.

**User Intent / Original Prompt.** (verbatim, dated)
- "the opencode.jsonc mcp godot tool doesn't work well with the agent starting and stopping the godot engine. the godot plugin does work correctly with the matching cli tooling." (2026-11-30)
- "the opencode.jsonc shall not have the MCP entry. the gdmcp cli is the primary way the agent shall interact with the godot project" (2026-11-30 — carried as R-2's context: the plugin serves the gdmcp CLI, no opencode.jsonc entry)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30 — item 2 "co-process launcher", item 3 "godot_mcp" plugin)
- "this spec crosses concerns. revise and split." (2026-12-01 — the split order)

## 2. Not Included

- Binary and CLI provisioning — sibling part #8: the vendored binary and `gdmcp` CLI are its deliverables.
- The game project skeleton `mukunum-akisuwok-mayuk/` — #4's deliverable; the launcher's target path and the plugin's vendoring location are contracts here, never a directory this spec creates.
- The gdUnit4 test harness — #3: a separate deliverable sharing the same vendored binary.
- The gdmcp CLI's version-pin record and the gdmcp-primary rule — #8's env doc owns them; this spec consumes the CLI.
- Windows/macOS binaries — single desktop platform (linux x86_64), matching the reviewed environment.
- Any engine code or game content — environment tooling only.

## 3. Requirements

- **R-1.** A launcher script SHALL start the Godot editor against the repo's game project (`mukunum-akisuwok-mayuk/`, #4 — the engine invocation carrying `--path <repo>/mukunum-akisuwok-mayuk`), then start OpenCode, and SHALL terminate its engine process on exit (trap on EXIT/INT/TERM), leaving no surviving engine process of its own after the launcher exits.
- **R-2.** The `godot_mcp` (Godot MCP Native v1.0.8) plugin SHALL be vendored in the game project's `addons/`, wired with its `MCPRuntimeProbe` autoload per the upstream install procedure, and enabled in the project's `editor_plugins/enabled`.
- **R-3.** The plugin's security configuration (`auto_start`, `security_level`, `rate_limit`) SHALL be recorded with its rationale in the environment doc #8 creates.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The launcher starts editor + OpenCode, and no engine process it spawned survives the launcher's exit | behavioral | launch → `pgrep -af 'Godot_v4.7-stable_linux'` lists a process whose arguments carry `--path <repo>/mukunum-akisuwok-mayuk`, engine running, and an `opencode` process observable (`pgrep -f opencode`) → exit launcher → engine pgrep empty |
| SC-2 | The plugin is vendored, enabled, and its autoload wired | structural | `grep` plugin.cfg present under `mukunum-akisuwok-mayuk/addons/godot_mcp/`; `project.godot` `editor_plugins/enabled` contains `godot_mcp`; `project.godot` autoload section contains `MCPRuntimeProbe` |
| SC-3 | The plugin security configuration is recorded with rationale in the environment doc | structural | read the doc; verify `auto_start`, `security_level`, `rate_limit`, and their rationale present |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #4 (game project baseline) | launcher target `mukunum-akisuwok-mayuk/` + plugin vendoring location — #4's files first in sequence at implementation | pending |
| #8 (sibling part) | vendored binary the launcher drives; `gdmcp` CLI the plugin serves; environment doc R-3 records into | satisfied (spec filed; its provisioning precedes this part at implementation) |
| `yurineko73/Godot-MCP-Native` releases `v1.0.8` | plugin source — vendored copy reviewed in `catacomb-paws/my-game/addons/godot_mcp/` (v1.0.8) | satisfied |
| `catacomb-paws` repo (read-only sibling) | reviewed launcher + plugin installation reference | satisfied |
| #2 (umbrella, recomposed) | this spec is its Part 2 — seams (binary path contract, env-doc ownership) recorded there | satisfied |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Sibling launcher | pattern source | `catacomb-paws/launch.sh` | read live 2026-11-30 (trap cleanup, 5s health gate, missing-binary path — note its `setup.sh` reference is dangling; #8's provisioning script replaces that shape) |
| Plugin identity + README | spec source | `catacomb-paws/my-game/addons/godot_mcp/plugin.cfg`, `README.md` | read live 2026-11-30: v1.0.8, "No Node.js dependency", 155 tools, HTTP/stdio transports |
| Rejected config | spec source (negative evidence) | `catacomb-paws/opencode.jsonc` `mcp.godot` | grep live 2026-11-30: `"type": "remote"`, `"url": "http://127.0.0.1:9080/mcp"` |
| Umbrella #2 recomposed | split authority | `.issues/2/spec.md` | read live 2026-12-01: developer split order + grounds recorded |

## 8. Cost Frame

- SC-1: one launch/exit cycle — seconds; skipping it leaves orphan engines eating memory and confusing sessions with stale MCP-serving processes.
- SC-2: greps — seconds; skipping it leaves a plugin vendored but never loaded, and the agent with no in-editor control path.
- SC-3: a read — seconds; skipping it leaves the plugin's network-exposed surface unrecorded — a deliberate configuration change with no recorded rationale.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Launcher run twice concurrently | each instance owns its engine PID; one exit kills only its own engine, never the other instance's | R-1 trap targets own PID |
| Engine process crashes at startup | launcher reports nonzero, skips OpenCode start, cleans up, exits | R-1 cleanup holds for abnormal exits |
| `mukunum-akisuwok-mayuk/` absent at launcher run | launcher exits with a clear missing-project error naming #4, never an engine launched against the wrong path | R-1 target path contract; dependency on #4 |
| Plugin security_level too permissive for shared use | security configuration recorded with rationale in the env doc; deliberate change documented there | R-3 |

## 10. Completion gate

Every success criterion (SC-1 … SC-3) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
