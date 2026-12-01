# [SPEC] Godot 4.7-stable binary + gdmcp CLI provisioning — standalone environment tooling (part of #2)

## 1. Intent and Executive Summary

**Problem Statement.** The repo has no reproducible Godot engine binary and no agent-usable Godot control CLI: a fresh clone cannot run Godot at all, and the tooling that does exist for driving Godot (the `gdmcp` CLI) is not provisioned at a documented repo-local path. These needs never touch the game project, but were bundled into the wider spec (#2) whose dependency on #4's baseline held them back; the developer ordered the concerns split.

**Root Cause / Motivation.** #2 originally carried the whole dev-environment concern as one spec. Its dependency table made #4 (game project baseline) a sequencing prerequisite — correct for the launcher and plugin-vendoring parts, wrong for pure provisioning, which touches nothing under the game project. Splitting isolates the provisioning so it can land and be verified without waiting on #4.

**Approach Chosen.** Carry exactly the provisioning subset of #2's reviewed toolset shape: an idempotent provisioning script downloading the Godot 4.7-stable editor binary to `.godotengine/Godot_v4.7-stable_linux.x86_64` (pattern reviewed live in sibling `catacomb-paws`, 2026-11-30); the `gdmcp` CLI (Godot MCP Native's companion) provisioned from the pinned upstream release channel at a documented repo-local path; the environment doc recording the pinning rule, update procedure, gdmcp-primary rule, and CLI path; and the opencode.jsonc exclusion the developer ruled (no godot `mcp` entry).

**Alternatives Considered & Why Discarded.**
- *Keep the whole environment as one spec (#2 unchanged)* — discarded on the developer's order ("this spec crosses concerns. revise and split.", 2026-12-01): two of #2's verification instruments required #4's `my-game/` which does not exist, blocking four deliverables that never touch the game project.
- *System-installed (un-pinned) Godot* — discarded: defeats the reproducibility/offline goals the reviewed vendoring doc states (reproducible builds, no per-clone download, version pinning), and risks drift against the project's `config/features`.
- *opencode.jsonc `mcp.godot` remote-URL server entry* — discarded on the developer's live ruling (2026-11-30): "the opencode.jsonc shall not have the MCP entry. the gdmcp cli is the primary way the agent shall interact with the godot project".

**Key Design Decisions.**
1. The binary download channel is godotengine.org's official download, pinned to 4.7-stable, extracted to `.godotengine/Godot_v4.7-stable_linux.x86_64` — matching the reviewed sibling's layout and the consumption contract both #3's harness runner and #9's launcher carry (recorded as the #2 umbrella's seam). Trade-off: a ~210 MB artifact in-tree, by design (offline reprovisionability).
2. The `gdmcp` CLI version is pinned to the plugin version (1.0.8) per the upstream release channel (`releases/download/v{version}/gdmcp-{version}-{target}.zip`, target `x86_64-unknown-linux-gnu`), even though the plugin itself is vendored in #9 — the pin is recorded here, the plugin-side match is asserted there. Trade-off: an upgrade touches a pin recorded in this part's env doc and a plugin vendored in #9, by design (see the #2 umbrella's seams).
3. One provisioning script with an atomic-extract idempotence rule covers both artifacts, not per-artifact commands. Trade-off: one failure-handling path to maintain; both artifacts idempotence-verified identically.

**User Intent / Original Prompt.** (verbatim, dated)
- "the opencode.jsonc shall not have the MCP entry. the gdmcp cli is the primary way the agent shall interact with the godot project" (2026-11-30, ruling carried from #2)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30 — item 1 "vendored Godot editor binary", item 3 "godot_mcp" CLI companion)
- "this spec crosses concerns. revise and split." (2026-12-01 — the split order; #2's §2 "Not Included" and §5 dependency grounds are the observed failure this split remediates)

## 2. Not Included

- The engine launcher and the launcher's start/stop lifecycle observation — sibling part #9: it launches against `my-game/` and its instruments require the game project.
- The `godot_mcp` plugin vendoring and autoload wiring, and the plugin security configuration's doc section — sibling part #9: plugin content lands in `my-game/addons/` (#4 territory).
- The game project skeleton `my-game/` — #4's deliverable, never created here.
- Windows/macOS binaries — single desktop platform (linux x86_64), matching the reviewed environment.
- Any engine code or game content — environment provisioning only.

## 3. Requirements

- **R-1.** A provisioning script SHALL download and extract the Godot 4.7-stable editor binary to `.godotengine/Godot_v4.7-stable_linux.x86_64` (official godotengine.org download channel, pinned 4.7-stable), make it executable, and SHALL be idempotent: with a same-version binary present it performs no destructive change (sha256-identical after re-run); with it absent it restores it. Extraction SHALL be atomic (temp-dir extract + move) — a failed download never leaves a half-extracted binary in place.
- **R-2.** A provisioning step SHALL download the `gdmcp` CLI from the upstream release channel pinned to 1.0.8 (URL `releases/download/v1.0.8/gdmcp-1.0.8-x86_64-unknown-linux-gnu.zip`), placing the CLI binary at a repo-local documented path, executable, and SHALL be idempotent under the same rule as R-1.
- **R-3.** An environment doc SHALL exist recording: the vendored binary's version-pinning rule (binary filename `.godotengine/Godot_v4.7-stable_linux.x86_64` ↔ project `config/features` `("4.7")` ↔ this doc), the binary update procedure (download new → replace → update referencing scripts → compatibility retest), the gdmcp-primary rule (the `gdmcp` CLI is the agent's primary interaction path with the Godot project — developer ruling 2026-11-30), and the documented repo-local path of the `gdmcp` CLI.
- **R-4.** The repo's opencode.jsonc SHALL NOT contain an `mcp` entry for godot — no remote-URL server registration, and no godot MCP server entry of any type (developer ruling 2026-11-30).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The vendored binary exists at `.godotengine/Godot_v4.7-stable_linux.x86_64`, is executable, and reports version 4.7-stable | behavioral | run the binary `--version` and match `4.7-stable` in output |
| SC-2 | Re-running the provisioning script with both artifacts present changes them not at all; deleting one and re-running the script restores it, executable and version-matched | behavioral | sha256 before/after an idempotent re-run; then delete binary → re-run → SC-1's instrument passes; delete CLI → re-run → SC-3's instrument passes |
| SC-3 | The `gdmcp` CLI runs and its version matches the pinned plugin version (1.0.8) | behavioral | run the CLI's version affordance; match 1.0.8 |
| SC-4 | The environment doc records all four items (binary pinning rule, binary update procedure, gdmcp-primary rule, gdmcp CLI's documented repo-local path) | structural | read the doc; verify each of the four items present |
| SC-5 | opencode.jsonc contains no godot `mcp` entry | structural | grep opencode.jsonc for a `godot` key inside an `mcp` block — zero matches |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #2 (umbrella, recomposed) | this spec is its Part 1 — the seams (binary path contract, CLI/plugin version pin, env-doc ownership) are recorded there | satisfied |
| godotengine.org/download | binary download source for R-1 | satisfied (download URL documented in the sibling's `docs/godotengine-directory.md`, read live 2026-11-30) |
| `yurineko73/Godot-MCP-Native` releases | gdmcp CLI download channel for R-2 — URL template `releases/download/v{version}/gdmcp-{version}-{target}.zip`, target `x86_64-unknown-linux-gnu` | satisfied (template recorded in the sibling's `my-game/addons/godot_mcp/cli_release.json`, read live 2026-11-30) |
| `catacomb-paws` repo (read-only sibling) | reviewed reference implementation for the vendoring pattern | satisfied |
| #9 (sibling part) | consumes this part's binary path and CLI pin; not a blocker for this part | satisfied |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-2, SC-3, SC-4 |
| R-3 | SC-4 |
| R-4 | SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Sibling vendoring doc | pattern source | `catacomb-paws/docs/godotengine-directory.md` | read live 2026-11-30 |
| Sibling binary | artifact evidence | `catacomb-paws/.godotengine/` | `ls` live 2026-11-30: binary + zip present (~210 MB total) |
| CLI release metadata | spec source (R-2 pin + URL template) | `catacomb-paws/my-game/addons/godot_mcp/cli_release.json` | read live 2026-11-30: URL template + linux target binary name `gdmcp` |
| Plugin identity + README | spec source (CLI version pin 1.0.8) | `catacomb-paws/my-game/addons/godot_mcp/plugin.cfg`, `README.md` | read live 2026-11-30: v1.0.8, gdmcp CLI section (releases channel, ~30k token reduction vs MCP) |
| Rejected config | spec source (negative evidence, R-4) | `catacomb-paws/opencode.jsonc` `mcp.godot` | grep live 2026-11-30: `"type": "remote"`, `"url": "http://127.0.0.1:9080/mcp"` |
| Umbrella #2 recomposed | split authority | `.issues/2/spec.md` | read live 2026-12-01: developer split order + grounds recorded |

## 8. Cost Frame

- SC-1/SC-3: one binary download + one CLI download — minutes, once; skipping either leaves the agent unable to run or drive Godot, which every subsequent spec's instruments depend on (the whole port work chain pays).
- SC-2: two checksum runs + one delete/re-run cycle — seconds; skipping it makes provisioning a one-shot ritual the next fresh clone cannot repeat (the sibling's own documented weakness: its `setup.sh` reference is dangling — no such file in that repo; this spec's R-1 replaces that shape with a real script).
- SC-4: a read — seconds; skipping it loses the pinning-rule and gdmcp-primary record every referencing script and session reads.
- SC-5: a grep — seconds; skipping it silently reintroduces the lifecycle-racing config the developer ruled out.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| No network during provisioning | script exits nonzero with the download URL + manual step in its error; never half-extracts (extract to temp, atomic move) | R-1 idempotence covers retry |
| gdmcp release unreachable | documented fallback (upstream CLI Tools tab manual download) recorded in the environment doc | R-3 update-procedure text |
| Version mismatch between binary and project features | pinning rule makes the mismatch visible (doc ↔ config ↔ filename); provisioning refuses non-4.7-stable downloads | R-1, R-3 |
| Provisioning re-run while an engine is serving | same-version artifacts short-circuit — no file touched behind a running reader | R-1 idempotence |

## 10. Completion gate

Every success criterion (SC-1 … SC-5) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
