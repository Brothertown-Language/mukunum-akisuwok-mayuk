# [SPEC] Godot 4.7-stable dev environment — umbrella over recomposed parts (binary/CLI provisioning #8; launcher + plugin integration #9)

## 1. Intent and Executive Summary

**Problem Statement.** The spec this record originally carried — the whole Godot dev-environment concern as one artifact — crossed concerns: four of its deliverables (vendored binary provisioning, CLI provisioning, environment doc, opencode.jsonc exclusion) never touch the game project, while two (launcher observation, plugin vendoring) require #4's `my-game/` baseline to exist, and the bundling held the independent halves hostage to a pending dependency.

**Root Cause / Motivation.** The developer ordered the split (2026-12-01): "this spec crosses concerns. revise and split." This record is accordingly recomposed into an umbrella: the standalone provision parts and the game-project-integrating parts now live in sibling specs, and this umbrella records the distribution, the seams between the parts, and the re-evaluation's grounds.

**Approach Chosen.** Umbrella over two parts: **#8** — Godot 4.7-stable binary + `gdmcp` CLI provisioning, environment doc, opencode.jsonc exclusion (no `my-game/` dependency); **#9** — engine launcher + `godot_mcp` plugin integration (requires #4's `my-game/`). The original reviewed toolset shape (sibling `catacomb-paws`, reviewed live 2026-11-30) is unchanged — only its distribution across specs moved.

**Alternatives Considered & Why Discarded.**
- *Keep #2 as one spec* — discarded on the developer's order; the observed failure is structural: one artifact carried a dependency that gated deliverables that have no need for it.
- *Three-way split (binary, CLI, integration)* — discarded: binary and CLI provisioning share the one provisioning script, the idempotence rule, and the environment doc; splitting them would duplicate the doc and script seams without separating concerns further.

**Key Design Decisions.**
1. The part count is two, split on the single natural fault line: does the deliverable require `my-game/` to exist and be verified? Trade-off: one provisioning script serves both artifacts (#8), so an upgrade procedure names one script.
2. The umbrella carries no requirements of its own — every requirement lives in exactly one part spec; the umbrella's content is parts, seams, and grounds only. Trade-off: a reader must follow the sibling references to see the requirements — the part bodies are self-sufficient.
3. **Authorization consequence (recorded per the recomposition protocol):** the implementation/PR authorization previously carried for the pre-split scope of this record was void at recomposition; the parts proceed only under the authorization the developer states for them.

**User Intent / Original Prompt.** (verbatim, dated)
- "review sibling repo `catacomb-paws` for godot tooling for use by the agent for development work. discuss." (2026-11-30)
- "the opencode.jsonc mcp godot tool doesn't work well with the agent starting and stopping the godot engine. the godot plugin does work correctly with the matching cli tooling." (2026-11-30)
- "the opencode.jsonc shall not have the MCP entry. the gdmcp cli is the primary way the agent shall interact with the godot project" (2026-11-30)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30)
- "this spec crosses concerns. revise and split." (2026-12-01 — the recomposition order this record executes)

## 2. Not Included

- No requirements live in this umbrella — every requirement lives in #8 or #9; this record states the distribution and seams only.
- The gdUnit4 test harness (#3) — a separate spec outside this recomposition, sharing the #8-provisioned binary.
- The game project skeleton `my-game/` — #4's deliverable; #9 consumes it as a contract.

## 3. Parts

| Part | Spec | Deliverables | `my-game/` dependency |
|---|---|---|---|
| Part 1 | #8 — Godot 4.7-stable binary + gdmcp CLI provisioning | provisioning script (binary + CLI, idempotent, atomic extract), environment doc, opencode.jsonc no-godot-mcp-entry rule | none |
| Part 2 | #9 — Engine launcher + godot_mcp plugin integration | launcher (editor `--path my-game` → OpenCode → trap-cleanup), plugin vendoring + autoload wiring, plugin security-config doc section | requires #4 |

## 4. Seams

1. **Binary path contract.** #8 provisions `.godotengine/Godot_v4.7-stable_linux.x86_64`; #9's launcher (R-1/SC-1) and #3's harness runner both consume that exact path. A rename is a cross-part change by construction.
2. **Version pin (quad-point).** Originally tri-point (binary filename ↔ `config/features` ↔ doc); the `gdmcp` CLI pin to the plugin version (1.0.8) extends it: #8 records the CLI pin and the binary/doc/filename triangle; #9 vendors the plugin at 1.0.8 and asserts the plugin-side match. An upgrade moves both parts' artifacts together.
3. **Environment doc ownership.** The environment doc is #8's deliverable — it records the binary pinning rule, update procedure, gdmcp-primary rule, and CLI path. #9's R-3/SC-3 appends the plugin security configuration section to the same doc: #8 creates and owns the doc, #9 owns its plugin-security section only.
4. **Control-path ruling.** The gdmcp-primary rule (developer ruling 2026-11-30) is recorded once, in #8's env doc; #9's plugin serves that CLI and no opencode.jsonc `mcp` entry exists anywhere (structural SC in #8).

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #8 (Part 1) | provisioning deliverables — verified and complete before #9 implements | pending |
| #9 (Part 2) | integration deliverables — sequenced after #8 and #4 | pending |
| #4 (game project baseline) | #9's launcher target and plugin location | pending |
| #3 (gdUnit4 harness) | consumes #8's binary for its runner | pending (#3 files first in sequence at implementation) |
| `catacomb-paws` (read-only sibling) | reviewed reference implementation all parts carry | satisfied |
| `yurineko73/Godot-MCP-Native` releases | CLI channel pinned in #8; plugin source vendored in #9 (v1.0.8) | satisfied |
| godotengine.org/download | binary download source named in #8's provisioning | satisfied |

## 6. Re-evaluation grounds

The recomposition was developer-ordered (2026-12-01: "this spec crosses concerns. revise and split."), reached after the completed approval-track exchange where the dependency conflict surfaced: #2's §5 stated "#4 files first in sequence at implementation" while #4 remained pending and unapproved, and #2's §2 excluded creating the very directory (§ "Not Included": the launcher's target path is "a contract here, not a directory this spec creates") that its instruments SC-3/SC-4 observe — a structural crossing, not a judgment call. The prior spec validation loop (3 rounds, terminal PASS 2026-11-30; recorded in `.issues/2/audit/validation.yaml`) validated the pre-split artifact; the part specs carry forward its remediated instruments (SC-1→#9 SC-1's opencode observation, --path args; doc-item checks extended to #8 SC-4).

## 7. Closure order

#8 and #9 close each by its own delivered work or triage verdict; this umbrella closes only after both parts have closed, as a verdict-backed closure recording the redistribution.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
