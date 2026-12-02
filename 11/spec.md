# [SPEC] Cherokee Numbers Maze — Godot 3.x→4.7+ code port

## 1. Intent and Executive Summary

**Problem Statement.** The Cherokee Numbers Maze codebase exists only as a Godot **3.x** project in sibling repo `NumbersMaze.godot` (`config_version=4`, GDScript 1.x; its own README states it must never be opened with a Godot 4.x editor) and cannot run in the engine environment this repo establishes. This is the "engine port" work the founding record stages (`mukunum-akisuwok-mayuk#1` §2). The 2026-12-01 recomposition of #4 separated the port from the baseline scaffold so each is one spec with one deliverable; #4 is the baseline this port builds on.

**Root Cause / Motivation.** The repo is the home of the Modern Mohegan numbers maze game; the developer ordered "add spec to upgrade code for godot 4.7+" — the existing maze code must move to the 4.7+ line this repo's environment targets, and the existing code is the starting asset (levels, dice logic, maze generation, UI, audio wiring). A 2026-12-01 scope review of #4 judged its bundled scope roadmap-fat; the developer ordered the split with the original revised as the first spec in the sequence, making the port a standalone spec.

**Approach Chosen.** Port the 3.x codebase into the `mukunum-akisuwok-mayuk/` baseline (#4): GDScript 1.x scripts ported to GDScript 2.x, `.tscn` scenes and resources imported clean under 4.7+, autoloads rewired onto the baseline's template autoload layer. Verification runs under the vendored 4.7-stable binary through an automated core-loop driver adapted from the source repo's scratch-harness pattern, as part of the gdUnit harness surface (#3).

**Alternatives Considered & Why Discarded.**
- *Upgrade `NumbersMaze.godot` in place* — discarded: a spec's scope covers exactly one repository and is filed in that store; the in-place route is that sibling repo's store. This repo needs its own 4.7+ codebase; the sibling stays a read-only reference (§2/Dependencies). An in-place sibling upgrade, if ever ordered, is a spec in that repo's store.
- *Rebuild the game from scratch without the 3.x code* — discarded: the directive upgrades *code* for 4.7+; the existing code is the starting asset, and a from-scratch rebuild discards working implementations with no stated problem behind it.
- *Port to an intermediate (earlier) Godot 4.x line* — discarded: the environment vendors 4.7-stable; a second engine version reintroduces the version-pinning drift the vendoring design exists to prevent.
- *Port standalone, not riding the baseline's template autoload layer* — discarded: the developer ordered the template incorporated (`#4`'s review item 5) and the reviewed wiring shows the UI layer riding it; a second autoload topology in one repo duplicates maintenance for no stated gain.

**Key Design Decisions.**
1. The port lands in `mukunum-akisuwok-mayuk/` riding #4's maaacks template autoload layer (AppConfig/SceneLoader/music/UI-sound controllers): the 3.x-native wiring is rewired to it. Trade-off: one-time port cost, recurring menu/scene-loader benefit.
2. The language content stays Cherokee during the port (placeholder-neutral). Mohegan content replacement is governed by the founding record's gates — entry-canon rule (#1 R-5), consultation register (#1 R-7), tribal-property gate (#1 R-8) — a separate later spec. Trade-off: game parity is verified against the existing content; content work follows on a verified base.
3. Port verification is the automated core-loop driver (the source repo's documented scratch-harness pattern — a level with dice, exercising the loop, exiting on success), not manual playthrough. Trade-off: driver authoring cost bought for an instrument-reproducible behavior claim.

**User Intent / Original Prompt.** (verbatim, dated)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" (2026-11-30)
- "add spec to upgrade code for godot 4.7+" (2026-11-30)
- "split the ticket out into proper specs, revising the original to be the first needed spec in the sequence" (2026-12-01)
- Founding record context (#1, verbatim): "Implementation of the game (engine port, audio pipeline, dice/maze content) — later specs stage work from this record."

## 2. Not Included

- The `mukunum-akisuwok-mayuk/` baseline and maaacks template scaffold itself — #4's scope; one spec per deliverable (the 2026-12-01 split). The port builds on it (Dependencies).
- Mohegan language-content replacement (word/audio) — governed by founding record #1's R-5 (entry-canon rule), R-7 (consultation register), R-8 (tribal-property gate); a later spec stages it on this verified base.
- Export presets (android/html5/tv — the 3.x source carries `export_presets*.cfg`) — desktop runtime only here.
- itch publishing — later release work.
- Any modification to the source repo `NumbersMaze.godot` — read-only dependency; its files are inputs, never edits.
- Multiplayer/co-op work — no reviewed requirement calls for it.

## 3. Requirements

- **R-1.** The Cherokee Numbers Maze codebase SHALL be upgraded into this repo as Godot 4.7+ code: every GDScript ported to GDScript 2.x, all scenes/resources importing with zero failures, and the game's autoloads and main scene wired in `mukunum-akisuwok-mayuk/project.godot`.
- **R-2.** The ported game SHALL run under the vendored 4.7-stable binary with its documented core loop executing: maze traversal, die pickup matching the level's challenge, exploding collected dice, and challenge completion advancing to a larger level (the source README's loop description).
- **R-3.** Port verification SHALL be automated: the source repo's scratch-harness pattern (`misc/TestScene.tscn`, a level-with-dice driver that exercises the loop and exits) SHALL have a 4.7+ equivalent driving the core behaviors as part of the gdUnit harness and test scene surface (#3).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Zero-fail import and no GDScript 1.x-only surface remains in ported scripts | structural | import logs (no fail entries); scripted scan of ported `.gd` files for 1.x-only tokens (`yield `, `onready `, 1.x-form `export(`, 1.x-only `Array()`/`Dictionary()` API calls) |
| SC-2 | The core loop executes: level load → die pickup → challenge completion, driven by the automated harness | behavioral | run the 4.7+ harness driver against the ported project; completion with the loop-state assertions passing |
| SC-3 | The main scene loads and the game loop reaches steady running state without script errors under the vendored binary | behavioral | headless launch probe with timeout: scene load completes and the loop runs clean to the probe's quit point |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #4 (project baseline) | `mukunum-akisuwok-mayuk/` project + template autoload layer the port lands into and rewires onto | pending (awaiting approval; the developer's sequence order files this port as the next-needed spec after it) |
| #3 (test harness) | gdUnit surface carries the port's automated verification (R-3/SC-2) | pending (awaiting approval) |
| #8 (binary + CLI provisioning) | vendored 4.7-stable binary the probes and driver run under | satisfied (delivered: version-verified 4.7.stable.official.5b4e0cb0f per merged PR #10, 2026-12-01) |
| Source repo `NumbersMaze.godot` (read-only sibling) | the 3.x codebase being upgraded — scripts/scenes/resources/autoloads | satisfied (read live 2026-11-30: `config_version=4`, GDScript 1.x class registry, main scene `main/Main.tscn`, scratch harness `misc/TestScene.tscn`) |
| #1 (founding record) | staging authority + content gates R-5/R-7/R-8 | satisfied (closed) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-3 |
| R-3 | SC-2 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Source codebase | port input | `NumbersMaze.godot/project.godot` | read live 2026-11-30: `config_version=4`, GDScript 1.x `_global_script_classes` registry, main scene `main/Main.tscn` |
| Source README | engine constraint + loop description | `NumbersMaze.godot/README.md` | read live 2026-11-30: "This is a Godot **3.x** project … never a Godot 4.x editor"; core loop sentence; scratch harness line |
| Scratch harness | verification pattern source | `NumbersMaze.godot/misc/TestScene.tscn` + README invocation | named live 2026-11-30 |
| #4 (baseline spec) | landing project + autoload layer | `mukunum-akisuwok-mayuk` #4 spec (`.issues/4/spec.md`) | read live 2026-12-01 (recompose scope of this split) |
| #3 (harness spec) | verification surface | `mukunum-akisuwok-mayuk` #3 spec | read live 2026-12-01: gdUnit4 v6.2.0 + headless runner + reports convention |
| #8 (provisioning) | vendored binary deliverable | merged PR #10 (evidence section) | read live 2026-12-01: executed version checks `4.7.stable.official.5b4e0cb0f` / `gdmcp 1.0.8` |
| Founding record | staging authority + content gates | `mukunum-akisuwok-mayuk#1` §§2,4 | read live 2026-11-30 |

## 8. Cost Frame

- SC-1: headless import + scripted token scan — minutes; skipping either leaves a port whose portability claim is unevidenced — a project that "exists" but cannot honestly claim 4.7+ code.
- SC-2: one harness run — minutes; skipping it means the port's parity claim rests on unverified hope — the founding record's engine-port deliverable fails its own staging promise.
- SC-3: one launch probe — minutes; skipping it ships a game that may dead-end the player at first launch.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A 3.x scene/script uses plugins/features 4.7 dropped | the import reports the failure; the port converts or replaces the mechanism — never suppresses the import error | R-1 zero-fail bar |
| A script mixes 1.x-only APIs with no 2.x equivalent in use | the 1.x-token scan flags it; the script is converted per the 2.x docs with behavior preserved | R-1 + SC-1 |
| Core-loop driver flakes against an autoload-order change | harness asserts loop state deterministically (fixture-driven scene, not menu-path-dependent) | R-3 harness design |
| Port produces divergent gameplay values (tuning drift) | the port preserves 3.x behavior; any intentional re-tuning is a separate stated change, never silent | R-2 parity reading |

## 10. Completion gate

Every success criterion (SC-1 … SC-3) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
