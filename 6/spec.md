# [SPEC] Game-studio agent scaffolding (.agents/)

## 1. Intent and Executive Summary

**Problem Statement.** The repo carries no game-studio workflow layer: no role/agent definitions, no studio skill cards, no asset/commit/push validation scripts, no session logging. Every session re-establishes studio process ad hoc instead of stepping into a defined one.

**Root Cause / Motivation.** The repo is bare (#1). The sibling review (2026-11-30) found the reviewed repo's `.agents/` tree — a TraftG/opencode-game-studio-inspired architecture (directors → leads → specialists; 37 studio skill cards: setup-engine, gate-check, perf-profile, playtest-report, sprint-plan, …; validator scripts validate-assets/commit/push; session loggers session-start/stop, log-agent, pre-compact, detect-gaps) — and the developer ordered item 7 incorporated. (The review report first stated 36 cards; the live-count verification during validation counted 37 — the tree's count stands.)

**Approach Chosen.** Adapt the reviewed scaffolding to this repo under `.agents/`; register the studio agent roster in this repo's root opencode.jsonc; restrict the roster to this repo's single engine (the reviewed roster's gamemaker-* specialists are engine-mismatched and excluded); carry the studio skill cards with repo-specific references generalized to this repo; adapt validator scripts and session loggers standalone-callable; respect the deck boundary — nothing under `.opencode/` is written.

**Alternatives Considered & Why Discarded.**
- *Carry the full 54-role roster including the gamemaker-* family verbatim* — discarded: `gamemaker-*` specialists address an engine this repo never uses; their registration is dead weight and dilutes dispatch targets. The tier structure and Godot-relevant roles are the incorporation's substance.
- *Wire the studio validators as a second git-hook system beside the deck's hooks* — discarded: the deck's hook surface (`.opencode/hooks/`, pre-commit/pre-push per the session hook inventory) is a read-only consuming checkout here; a parallel hook wiring risks double-execution and unowned maintenance. Validators ship standalone-callable (studio cards invoke them at the workflow moment), no git-hooks redirection.
- *Write studio registration into the deck's opencode.jsonc (deck mount)* — discarded: deck-consumption boundary — the deck checkout is read-only; studio registrations live in the repo's own root config.

**Key Design Decisions.**
1. Roster restriction rule (crisp): the registered roster is the reviewed role set minus the engine-mismatched `gamemaker-*` family; the tier structure (directors → leads → specialists) is retained. Engine-agnostic studio functions (design, QA, art/audio, release, narrative, localization, live-ops) stay in scope — the exclusion list names an engine family, not a judgment case-by-case.
2. Coexistence rule: this repo's deck (`.opencode/`) remains authoritative for floor-level agent function (hooks, floor, skills); the studio layer is repo-local content registered via the repo-root opencode.jsonc and invoked from studio cards. Studio validators never replace deck hooks.
3. Skill cards are adapted, not copied blind: repo-specific references (paths, engine version, studio names) generalize to this repo's surfaces. The card *set* is carried; card *content* targets this repo.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim)
- "review sibling repo `catacomb-paws` for godot tooling for use by the agent for development work. discuss."
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — item 7 per the review's inventory: "Studio scaffolding (.agents/) — TraftG-style game-studio org: 54 subagents, 36 skill cards (setup-engine.md, perf-profile.md, playtest-report.md, gate-check.md…), and hook scripts (validate-assets.sh, validate-commit.sh, validate-push.sh) — engine-adjacent workflow tooling, not Godot-specific". (The inventory's 36 stands as quoted; the Root Cause correction above carries the verified live count.)

## 2. Not Included

- The gamemaker-* specialist roster (seven `gamemaker-*` role files in the reviewed tree) — engine mismatch.
- Any modification under `.opencode/` (deck read-only in this consuming checkout).
- CI pipelines — none exist; studio validators run at the workflow moment, not in CI.
- Changes to the founding record or the deck itself.

## 3. Requirements

- **R-1.** The `.agents/` tree SHALL exist with agents/, skills/, rules/, scripts/ structure adapted from the reviewed scaffolding.
- **R-2.** The repo-root opencode.jsonc SHALL register the studio agent roster — tier structure retained, Godot-relevant roles only (no gamemaker-\* registrations) — and its `instructions` SHALL include the AGENTS.md pointer and rules includes per the reviewed pattern.
- **R-3.** The validator scripts (`validate-assets.sh`, `validate-commit.sh`, `validate-push.sh`) and session loggers (`session-start.sh`, `session-stop.sh`, `log-agent.sh`, `pre-compact.sh`, `detect-gaps.sh`) SHALL be adapted and callable standalone (documented invocation, sensible zero-state behavior).
- **R-4.** The studio skill cards SHALL be carried into `.agents/skills/` with repo-specific references generalized from the sibling repo to this repo.
- **R-5.** The studio scaffolding SHALL NOT modify anything under `.opencode/` (deck read-only boundary); studio registrations live in the repo-root opencode.jsonc only.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `.agents/` structure present (agents/, skills/, rules/, scripts/ + session-log/doc dirs per the adapted layout) | structural | tree check against R-1's structure |
| SC-2 | opencode.jsonc parses (jsonc-valid); every registered agent's definition/instruction file reference resolves to an existing file; and the instructions array carries the AGENTS.md pointer entry and the rules include entry, whose target directory exists non-empty | structural | parse the jsonc; link-check resolved file references; grep the instructions array for both required include entries; verify the rules include's target directory exists non-empty |
| SC-3 | Each validator/logger script executes on an empty/quiet state without unhandled failure | behavioral | run each script once (assets/commit/push validators + loggers); observe exit + output |
| SC-4 | Roster restricted: zero gamemaker-* agent registrations, tier structure visibly retained | structural | grep the roster for gamemaker — zero matches; count tier levels in registered roles |
| SC-5 | No writes under `.opencode/` attributable to this work | behavioral | git status confined to `.agents/`, repo-root config, docs — `.opencode/` clean |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Review of `catacomb-paws/.agents/` | pattern + content source — 37 skill cards (counted live 2026-11-30), roster files, validator/logger scripts | satisfied (listed + read live 2026-11-30) |
| Reviewed opencode.jsonc registration | registration pattern — agent entries (mode/temperature/options/prompt file refs) + `instructions` includes | satisfied (grep live 2026-11-30) |
| Deck (`.opencode/`) | boundary only — no dependency on deck content; deck remains authoritative for floor functions | satisfied (read-only; boundary recorded) |
| #2 (dev environment) | the setup-engine/gate-check cards reference the environment's surfaces (binary path, launcher, gdmcp) — sequencing at adaptation time, not a blocker of R-1..R-4 | pending (not blocking) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-4 |
| R-3 | SC-3 |
| R-4 | SC-1 (cards under skills/), SC-2 (referenced files resolve) |
| R-5 | SC-5 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Reviewed `.agents/` tree | pattern + content source | `catacomb-paws/.agents/` (agents/, skills/, rules/, scripts/, hooks/, docs/) | `ls` live 2026-11-30 (7 `gamemaker-*` agent files counted; 37 skill cards counted; validator + logger scripts) |
| Reviewed README studio claim | framing source | `catacomb-paws/README.md` §AI Agent Architecture | read live 2026-11-30 ("54 coordinated subagents across a 3-tier hierarchy … inspired by TraftG/opencode-game-studio") |
| Registration pattern | spec source | `catacomb-paws/opencode.jsonc` (agent entries, instructions array, mcp block) | grep live 2026-11-30 |
| Validator scripts | adapted-script source | `catacomb-paws/.agents/scripts/validate-assets.sh`, `validate-commit.sh`, `validate-push.sh` | listed live 2026-11-30 |
| Hook inventory | boundary evidence | this repo's session-init hook inventory (`.opencode/hooks/` pre-commit/pre-push) | session-init output, 2026-11-30 |

## 8. Cost Frame

- SC-1/SC-2: tree + parse + link checks — minutes; skipping them leaves a scaffolding whose registration points at missing files (every dispatch targeting it fails on first use).
- SC-3: one run per script (~9 scripts) — minutes; skipping it ships process tools never proven runnable — discovered broken only at the stress moment that needs them (the runbook principle: exact commands, verified).
- SC-4/SC-5: greps + git status — seconds; skipping SC-4 ships engine-mismatched roles; skipping SC-5 risks deck-integrity violation (the deck-consumption boundary's one hard line).

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A studio card references sibling-repo paths | adaptation generalizes the reference to this repo's surface at carry time; SC-2's link check catches misses | R-4 |
| opencode.jsonc schema drift vs the reviewed file (versions differ) | registration is validated at parse + link level (SC-2), not byte-copied; schema-key mistakes surface at parse/first-load | R-2 |
| A validator needs staged content that doesn't exist yet | validators exit non-fatally on empty state (runnable, informative — the pre-compact/detect-gaps pattern) | R-3 |
| A future card wants engine-mismatched scope | the roster rule (Godot-relevant only) is the filter; the card set is engine-adjacent and stays | R-2 roster restriction |

## 10. Completion gate

Every success criterion (SC-1 … SC-5) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
