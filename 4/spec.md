# [SPEC] Godot 4.7+ game project baseline — skeleton, maaacks template, and the 3.x→4.7+ maze code upgrade

## 1. Intent and Executive Summary

**Problem Statement.** No game project exists in this repo. The maze codebase exists only as a Godot **3.x** project in sibling repo `NumbersMaze.godot` (`config_version=4`, GDScript 1.x; its own README states it must never be opened with a Godot 4.x editor) and cannot run in the engine environment this repo establishes (#2). The founding record stages exactly this "engine port" work (`mukunum-akisuwok-mayuk#1` §2) as later-spec work.

**Root Cause / Motivation.** The repo is the home of the Modern Mohegan numbers maze game (founding record #1: identity, tagline, canonicity rules), with implementation staged to later specs. The developer ordered review item 5 incorporated (maaacks_game_template — the reviewed game-template addon providing menus/autoloads the sibling project's UI layer rides) and separately ordered "add spec to upgrade code for godot 4.7+" — the existing maze code must move to the 4.7+ line this repo's environment targets.

**Approach Chosen.** Stand up the `my-game/` Godot 4.7+ project skeleton in this repo; vendor `maaacks_game_template` as the menu/autoload scaffold; upgrade the Cherokee Numbers Maze codebase — GDScript 1.x scripts, `.tscn` scenes, resources, autoloads — from Godot 3.x to Godot 4.7+ in this repo, with the ported project running under the vendored 4.7-stable binary and its documented core loop executing, verified through the harness (#3) and an automated core-loop driver adapted from the source repo's scratch-harness pattern.

**Alternatives Considered & Why Discarded.**
- *Upgrade `NumbersMaze.godot` in place* — discarded: a spec's scope covers exactly one repository and is filed in that store; the in-place route is that sibling repo's store. This repo needs its own 4.7+ codebase; the sibling stays a read-only reference (recorded in §2/Dependencies). If the developer later orders an in-place sibling upgrade, that is a spec in that repo's store.
- *Rebuild the game from scratch without the 3.x code* — discarded: the directive upgrades *code* for 4.7+; the existing code is the starting asset (levels, dice logic, maze generation, UI, audio wiring), and a from-scratch rebuild discards working implementations with no stated problem behind it.
- *Port to an intermediate (earlier) Godot 4.x line* — discarded: the environment (#2) vendors 4.7-stable; a second engine version reintroduces the version-pinning drift the vendoring design exists to prevent.

**Key Design Decisions.**
1. The port lands in `my-game/` alongside the maaacks template scaffold (review item 5), mirroring the reviewed sibling's layout (`my-game/` with `addons/`, `scenes/`, `scripts/`, `assets/`). Trade-off: the maze code must adapt to the template's autoload layer (AppConfig/SceneLoader/music controllers) rather than its 3.x-native wiring — one-time port cost, recurring menu/scene-loader benefit.
2. The language content stays Cherokee during the port (placeholder-neutral). The Mohegan content replacement is governed by the founding record's canonicity rule (#1 R-5), consultation register (#1 R-7), and tribal-property gate (#1 R-8) — a separate later spec. Trade-off: game parity is verified against the existing content, then content work follows on a verified base.
3. Port verification is the automated core-loop driver (the source repo's documented scratch-harness pattern — a level with dice, exercising the loop, exiting on success), not manual playthrough: the port's behavior claim must be instrument-reproducible.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — item 5 per the review's inventory: "maaacks_game_template — stock game template — menus, AppConfig/SceneLoader/music/UI-sound autoloads, translations; the project's autoload layer largely rides it (+ one custom PartySession autoload)".
- "add spec to upgrade code for godot 4.7+"
- Founding record context (#1, verbatim): "Implementation of the game (engine port, audio pipeline, dice/maze content) — later specs stage work from this record."

## 2. Not Included

- Mohegan language-content replacement (word/audio) — governed by founding record #1's R-5 (entry-canon rule), R-7 (consultation register), R-8 (tribal-property gate); a later spec stages it on this verified base.
- Export presets (android/html5/tv — the 3.x source carries `export_presets*.cfg`) — desktop runtime only here; export targets are later surface.
- itch publishing — later release work.
- Any modification to the source repo `NumbersMaze.godot` — read-only dependency; its files are inputs, never edits.
- Multiplayer/co-op work — no reviewed requirement calls for it (the review's item 6 `couch_party` was deliberately not in the developer's incorporation list).

## 3. Requirements

- **R-1.** `my-game/` SHALL be a Godot 4.7+ project: `project.godot` with `config_version=5`, features `PackedStringArray("4.7")`, a wired main scene, importable with zero errors by the vendored 4.7-stable binary (#2).
- **R-2.** `maaacks_game_template` SHALL be vendored in `my-game/addons/`, its install-procedure autoloads (AppConfig, SceneLoader, music controller, UI-sound controller) wired per the upstream install procedure, its plugin enabled, and its menus enabled and functional under 4.7.
- **R-3.** The Cherokee Numbers Maze codebase SHALL be upgraded into this repo as Godot 4.7+ code: every GDScript ported to GDScript 2.x, all scenes/resources importing clean, and the game's autoloads and main scene wired in `my-game/project.godot`.
- **R-4.** The ported game SHALL run under the vendored 4.7-stable binary with its documented core loop executing: maze traversal, die pickup matching the level's challenge, exploding collected dice, and challenge completion advancing to a larger level (the source README's loop description).
- **R-5.** Port verification SHALL be automated: the source repo's scratch-harness pattern (`misc/TestScene.tscn`, a level-with-dice driver that exercises the loop and exits) SHALL have a 4.7+ equivalent driving the core behaviors as part of the gdUnit harness and test scene surface (#3).

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `my-game/project.godot` declares `config_version=5` and features `("4.7")`; a headless import with the vendored binary completes with exit 0 | behavioral | run the vendored binary headless import/quit probe; parse exit code; grep features line |
| SC-2 | Template autoloads are wired and the maaacks plugin is enabled | structural | grep `project.godot`: the autoload block carries the AppConfig/SceneLoader/music-controller/UI-sound-controller entries; `editor_plugins/enabled` carries `addons/maaacks_game_template/plugin.cfg` |
| SC-3 | Zero-fail import and no GDScript 1.x-only surface remains in ported scripts | structural | import logs (no fail entries); scan ported `.gd` files for 1.x-only tokens (`yield `, `onready `, `export(` in the 1.x form, 1.x-only `Array()`/`Dictionary()` API calls) via a scripted scan |
| SC-4 | The core loop executes: level load → die pickup → challenge completion, driven by the automated harness | behavioral | run the 4.7+ harness driver against the ported project; completion with the loop-state assertions passing |
| SC-5 | The main scene loads and the game loop reaches steady running state without script errors under the vendored binary | behavioral | headless launch probe with timeout: scene load completes and the loop runs clean to the probe's quit point |
| SC-6 | A template menu scene loads under the vendored binary | behavioral | headless launch probe of a menu scene path |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #2 (dev environment) | vendored 4.7-stable binary imports/runs the project | pending (files in sequence at implementation) |
| #3 (test harness) | gdUnit surface carries the port's automated verification | pending |
| Source repo `NumbersMaze.godot` (read-only sibling) | the 3.x codebase being upgraded — scripts/scenes/resources/autoloads | satisfied (read live 2026-11-30: `config_version=4`, GDScript 1.x class registry, main scene `main/Main.tscn`, scratch harness `misc/TestScene.tscn`) |
| maaacks upstream | template source — vendored copy reviewed in `catacomb-paws/my-game/addons/maaacks_game_template/` | satisfied |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-6 |
| R-3 | SC-3 |
| R-4 | SC-4, SC-5 |
| R-5 | SC-4 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Source codebase | port input | `NumbersMaze.godot/project.godot` | read live 2026-11-30: `config_version=4`, GDScript 1.x `_global_script_classes` registry, main scene `main/Main.tscn` |
| Source README | engine constraint + loop description | `NumbersMaze.godot/README.md` | read live 2026-11-30: "This is a Godot **3.x** project … never a Godot 4.x editor"; core loop sentence; scratch harness line |
| Scratch harness | verification pattern source | `NumbersMaze.godot/misc/TestScene.tscn` + README invocation | named live 2026-11-30 |
| Template addon | vendor source (item 5) | `catacomb-paws/my-game/addons/maaacks_game_template/` | listed live 2026-11-30 (plugin enabled in reviewed project.godot; autoloads enumerated) |
| Reviewed project wiring | template integration reference | `catacomb-paws/my-game/project.godot` | read live 2026-11-30 (autoload set + plugin enablement) |
| Founding record | staging authority + content gates | `mukunum-akisuwok-mayuk#1` §§2,4 | read live 2026-11-30 |

## 8. Cost Frame

- SC-1/SC-3/SC-5: headless import/scan/probe runs — minutes each; skipping any leaves a project that "exists" but whose portability claim is unevidenced — the port's entire purpose.
- SC-2: grep set only — minutes; skipping it ships an unwired template (autoloads or plugin flag unverified) that surfaces as a dead launch, not as an import error.
- SC-4: one harness run — minutes; skipping it means the port's parity claim rests on unverified hope — the founding record's engine-port deliverable fails its own staging promise.
- SC-6: one launch probe — minutes; skipping it ships a menu layer that may dead-end the game at first use.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A 3.x scene uses plugins/features 4.7 dropped | the import reports the failure; the port converts or replaces the mechanism — never suppresses the import error | R-3 zero-fail bar |
| A script mixes 1.x-only APIs with no 2.x equivalent in use | the 1.x-token scan flags it; the script is converted per the 2.x docs with the behavior preserved | R-3 + SC-3 |
| Core-loop driver flakes against an autoload-order change | harness asserts loop state deterministically (fixture-driven scene, not menu-path-dependent) | R-5 harness design |
| maaacks install wizard requires editor interaction | the wizard's state is set via its settings keys (the reviewed `project.godot` carries `disable_install_*` keys as the working reference) | R-2 upstream-install procedure |
| Port produces divergent gameplay values (tuning drift) | the port preserves 3.x behavior; any intentional re-tuning is a separate stated change, never silent | R-4 parity reading |

## 10. Completion gate

Every success criterion (SC-1 … SC-6) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
