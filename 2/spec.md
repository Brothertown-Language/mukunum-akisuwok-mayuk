# [SPEC] Godot 4.7-stable dev environment — vendored binary, engine-lifecycle launcher, gdmcp agent control path

## 1. Intent and Executive Summary

**Problem Statement.** This repo has no Godot development environment: no engine binary, no engine-start/stop tooling, and no agent control path to drive a Godot project. The engine-port work this repo stages (`mukunum-akisuwok-mayuk#1` §2, implemented under #4) cannot start — the agent cannot run Godot, drive scenes or scripts, or do so across engine start/stop cycles without orphaned processes.

**Root Cause / Motivation.** The repo was created bare for the Modern Mohegan numbers maze (founding record #1); its tooling baseline must exist before engine work. The sibling game repo `catacomb-paws` carries a proven toolset of exactly this shape — vendored 4.7-stable binary, co-process launcher, in-editor MCP plugin with companion CLI — reviewed live this session (2026-11-30). The developer ordered the review's items 1, 2, 3 incorporated, and ruled the control-path design from their own observed finding.

**Approach Chosen.** Adopt the reviewed toolset shape: a reprovisionable vendored Godot 4.7-stable editor binary under `.godotengine/` (documented per the sibling's vendoring doc, with the sibling's dangling `setup.sh` reference replaced by a real provisioning script), a launcher script that starts the engine and OpenCode and guarantees engine termination on exit, and the `godot_mcp` (Godot MCP Native v1.0.8) in-editor plugin plus its companion `gdmcp` CLI as the agent's primary path to the Godot project.

**Alternatives Considered & Why Discarded.**
- *opencode.jsonc `mcp.godot` remote-URL server entry* (`http://127.0.0.1:9080/mcp`, as shipped in `catacomb-paws/opencode.jsonc`) — discarded on the developer's live finding (2026-11-30): "the opencode.jsonc mcp godot tool doesn't work well with the agent starting and stopping the godot engine. the godot plugin does work correctly with the matching cli tooling." Ruling: "the opencode.jsonc shall not have the MCP entry."
- *System-installed (un-pinned) Godot* — discarded: defeats the reproducibility/offline goals the reviewed vendoring doc states (reproducible builds, no per-clone download, version pinning), and risks drift against the project's `config/features`.
- *Remote-opencode MCP wiring with deny-toggled permissions (the sibling's per-agent `godot_*` allow/deny pattern)* — discarded: the deny/allow permission toggles re-route the same lifecycle-racing transport the finding rejected; they do not fix it.

**Key Design Decisions.**
1. The `gdmcp` CLI is the agent's primary interaction path with the Godot project; opencode.jsonc carries no godot `mcp` entry (developer ruling, 2026-11-30). Trade-off: tool-call context cost is actually reduced (~30k tokens vs MCP per the upstream README), at the cost of requiring the CLI's version to track the vendored plugin's.
2. Engine lifecycle is anchored to one owning process: the launcher starts the editor and kills its own engine PID on EXIT/INT/TERM (trap pattern from the reviewed `launch.sh`), so stop-start cycles never orphan an engine serving the MCP plugin. Trade-off: the launcher serializes engine+opencode startup; it does not daemonize.
3. Version pinning is tri-point: binary filename `Godot_v4.7-stable_linux.x86_64` ↔ `project.godot` `config/features` `("4.7")` ↔ the environment doc. Trade-off: renaming during an upgrade touches three surfaces, by design.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim)
- "review sibling repo `catacomb-paws` for godot tooling for use by the agent for development work. discuss."
- "the opencode.jsonc mcp godot tool doesn't work well with the agent starting and stopping the godot engine. the godot plugin does work correctly with the matching cli tooling."
- "the opencode.jsonc shall not have the MCP entry. the gdmcp cli is the primary way the agent shall interact with the godot project"
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — items 1–3 per the review's inventory: (1) vendored Godot editor binary, (2) `launch.sh` co-process launcher, (3) `godot_mcp` — Godot MCP Native.

## 2. Not Included

- The game project skeleton the launcher targets (#4's deliverable) — the launcher's target path is a contract here, not a directory this spec creates.
- The gdUnit4 test harness (#3) — separate deliverable, shares the vendored binary.
- The game-studio `.agents/` scaffolding (#6) — process layer, not engine tooling.
- Windows/macOS binaries — single desktop platform (linux x86_64), matching the reviewed environment.
- Any engine code or game content — environment provisioning only.

## 3. Requirements

- **R-1.** A provisioning script SHALL download and extract the Godot 4.7-stable editor binary to `.godotengine/Godot_v4.7-stable_linux.x86_64`, make it executable, and SHALL be idempotent: with a same-version binary present it performs no destructive change; with it absent it restores it.
- **R-2.** An environment doc (the sibling's `docs/godotengine-directory.md` adapted) SHALL record: the vendored binary's version-pinning rule (binary filename ↔ project `config/features` ↔ this doc), the binary update procedure (download new → replace → update referencing scripts → compatibility retest), and the MCP plugin's security configuration (`auto_start`, `security_level`, `rate_limit`) with its rationale.
- **R-3.** A launcher script SHALL start the Godot editor against the repo's game project (`my-game/`, #4), then start OpenCode, and SHALL terminate its engine process on exit (trap on EXIT/INT/TERM), leaving no surviving engine process of its own after the launcher exits.
- **R-4.** The `godot_mcp` (Godot MCP Native v1.0.8) plugin SHALL be vendored in the game project's `addons/`, wired with its `MCPRuntimeProbe` autoload per the upstream install procedure, and enabled in the project's `editor_plugins/enabled`.
- **R-5.** The companion `gdmcp` CLI SHALL be provisioned from the upstream release channel pinned to the matched plugin version (1.0.8; linux target `x86_64-unknown-linux-gnu`), at a documented repo-local path.
- **R-6.** This repo's opencode.jsonc SHALL NOT contain an `mcp` entry for godot — no remote-URL server registration, and no godot MCP server entry of any type.
- **R-7.** The `gdmcp` CLI SHALL be the agent's primary interaction path with the Godot project, recorded as such in the environment doc.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The vendored binary exists at `.godotengine/Godot_v4.7-stable_linux.x86_64`, is executable, and reports version 4.7-stable | behavioral | run the binary `--version` and match `4.7-stable` in output |
| SC-2 | Re-running the provisioning script with the binary present changes it not at all; deleting the binary and re-running restores it executable and version-matched | behavioral | sha256 before/after an idempotent re-run; then delete → re-run → SC-1's instrument passes |
| SC-3 | The launcher starts editor + OpenCode, and no engine process it spawned survives the launcher's exit | behavioral | launch → `pgrep -af 'Godot_v4.7-stable_linux'` lists a process whose arguments carry `--path <repo>/my-game`, engine running, and an `opencode` process observable (`pgrep -f opencode`) → exit launcher → engine pgrep empty |
| SC-4 | The plugin is vendored, enabled, and its autoload wired | structural | `grep` plugin.cfg present under `my-game/addons/godot_mcp/`; `project.godot` `editor_plugins/enabled` contains `godot_mcp`; `project.godot` autoload section contains `MCPRuntimeProbe` |
| SC-5 | The `gdmcp` CLI runs and its version matches the vendored plugin's (1.0.8) | behavioral | run the CLI's version affordance; match 1.0.8 |
| SC-6 | opencode.jsonc contains no godot `mcp` entry | structural | grep opencode.jsonc for a `godot` key inside an `mcp` block — zero matches |
| SC-7 | The environment doc records all five items (pinning rule, update procedure, security configuration, gdmcp-primary rule, gdmcp CLI's documented repo-local path) | structural | read the doc; verify each of the five items present |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #4 (game project baseline) | launcher target `my-game/` + plugin vendoring location | pending (#4 files first in sequence at implementation) |
| `yurineko73/Godot-MCP-Native` releases | gdmcp CLI download channel — URL template `releases/download/v{version}/gdmcp-{version}-{target}.zip`, target `x86_64-unknown-linux-gnu` | satisfied (template recorded in the sibling's `my-game/addons/godot_mcp/cli_release.json`, read live 2026-11-30) |
| godotengine.org/download | binary download source | satisfied (documented in the sibling's `docs/godotengine-directory.md`, read live) |
| `catacomb-paws` repo (read-only sibling) | reviewed reference implementation | satisfied |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-7 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5, SC-7 |
| R-6 | SC-6 |
| R-7 | SC-7, SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Sibling vendoring doc | pattern source | `catacomb-paws/docs/godotengine-directory.md` | read live 2026-11-30 |
| Sibling launcher | pattern source | `catacomb-paws/launch.sh` | read live 2026-11-30 (trap cleanup, 5s health gate, missing-binary path — note its `setup.sh` reference is dangling: no such file in that repo; this spec's R-1 replaces it with a real script) |
| Sibling binary | artifact evidence | `catacomb-paws/.godotengine/` | `ls` live 2026-11-30: binary + zip present (210 MB total) |
| Plugin identity + README | spec source | `catacomb-paws/my-game/addons/godot_mcp/plugin.cfg`, `README.md` | read live 2026-11-30: v1.0.8, "No Node.js dependency", 155 tools, HTTP/stdio transports, gdmcp CLI section (releases channel, ~30k token reduction) |
| CLI release metadata | spec source | `catacomb-paws/my-game/addons/godot_mcp/cli_release.json` | read live 2026-11-30: URL template + linux target binary name `gdmcp` |
| Rejected config | spec source (negative evidence) | `catacomb-paws/opencode.jsonc` `mcp.godot` | grep live 2026-11-30: `"type": "remote"`, `"url": "http://127.0.0.1:9080/mcp"` |
| Founding record | staging authority | `mukunum-akisuwok-mayuk#1` §2 | read live 2026-11-30: "Implementation of the game (engine port, audio pipeline, dice/maze content) — later specs stage work from this record" |

## 8. Cost Frame

- SC-1/SC-5: one binary download + one CLI download — minutes, once; skipping either leaves the agent unable to run or drive Godot, which every subsequent spec's instruments depend on (the whole port work chain pays).
- SC-2: two checksum runs — seconds; skipping it makes the binary provisioning a one-shot ritual the next fresh clone cannot repeat (the sibling's own documented weakness: its `setup.sh` doesn't exist).
- SC-3: one launch/exit cycle — seconds; skipping it leaves orphan engines eating memory and confusing sessions with stale MCP-serving processes.
- SC-4/SC-6/SC-7: greps and a read — seconds; skipping SC-6 silently reintroduces the lifecycle-racing config the developer ruled out.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| No network during provisioning | script exits nonzero with the download URL + manual step in its error; never half-extracts (extract to temp, atomic move) | R-1 idempotence covers retry |
| Launcher run twice concurrently | each instance owns its engine PID; one exit kills only its own engine, never the other instance's | R-3 trap targets own PID |
| Engine process crashes at startup | launcher reports nonzero, skips OpenCode start, cleans up, exits | R-3 cleanup holds for abnormal exits |
| gdmcp release unreachable | documented fallback (upstream CLI Tools tab manual download) recorded in the environment doc | R-2 update-procedure text |
| Version mismatch between binary and project features | pinning rule makes the mismatch visible (doc ↔ config ↔ filename); provisioning refuses non-4.7-stable downloads | R-2 |
| Plugin security_level too permissive for shared use | security configuration recorded with rationale in the env doc; deliberate change documented there | R-2 |

## 10. Completion gate

Every success criterion (SC-1 … SC-7) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
