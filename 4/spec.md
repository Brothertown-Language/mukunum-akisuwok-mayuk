# [SPEC] Godot 4.7+ project baseline — `mukunum-akisuwok-mayuk/` skeleton + maaacks template scaffold

## 1. Intent and Executive Summary

**Problem Statement.** No game project exists in this repo. This repo's engine environment targets the vendored Godot 4.7-stable line, and every game-facing spec stages from a `mukunum-akisuwok-mayuk/` baseline that does not exist: the launcher/plugin integration spec (#9) targets `mukunum-akisuwok-mayuk/` outright, the harness (#3) vendors into `mukunum-akisuwok-mayuk/addons/`, and the maze code port (#11) lands into it. The reviewed game-template scaffold (maaacks_game_template — review item 5) is the ordered menu/autoload layer the game-facing work rides.

**Root Cause / Motivation.** The repo is the home of the Modern Mohegan numbers maze game (founding record #1). The developer ordered review item 5 incorporated (maaacks_game_template — the reviewed game-template addon providing menus/autoloads) and bundled a 2026-11-30 scope that originally carried the 3.x→4.7+ code port with it. A 2026-12-01 scope review judged that bundle roadmap-fat — its SC set partitioned into two disjoint verifiable sets over disjoint code surfaces, and the bundling parked the verifiable-today baseline behind the port's pending harness dependency. The developer ordered the split with the original revised as "the first needed spec in the sequence" — this record.

**Approach Chosen.** Stand up the `mukunum-akisuwok-mayuk/` Godot 4.7+ project skeleton mirroring the reviewed sibling's layout (`mukunum-akisuwok-mayuk/` with `addons/`, `scenes/`, `scripts/`, `assets/`); vendor `maaacks_game_template` as the menu/autoload scaffold with its install-procedure autoloads wired and its plugin enabled under 4.7. Verification: headless import probe (exit 0), autoload/plugin grep set, and a template menu scene launch probe — three checks that all pass with zero game code present.

**Alternatives Considered & Why Discarded.**
- *Defer the template to its own spec, keep the skeleton alone* — discarded: a bare skeleton is a container without an independently verifiable deliverable; skeleton + template is the baseline unit whose verification (SC-1…SC-3) completes without game code, which is what makes it "first in the sequence".
- *Hand-roll a menu/autoload scaffold instead of the template* — discarded: the developer ordered the reviewed template (item 5); a bespoke scaffold discards the reviewed, working reference and duplicates its maintenance.
- *Keep the original bundle (baseline + port in one spec)* — discarded on the 2026-12-01 split order: the port's verification surface (#3, pending) gated deliverables with no need for it — the same structural failure #2's recomposition had already witnessed in this store.

**Key Design Decisions.**
1. The layout mirrors the reviewed sibling's structure (`catacomb-paws/my-game/` with `addons/`, `scenes/`, `scripts/`, `assets/`); this repo's folder carries the game's canonical name per the naming default (#18's R-1). Trade-off: the maze port (#11) must adapt to the template's autoload layer rather than its 3.x-native wiring — one-time port cost, recurring menu/scene-loader benefit.
2. The maaacks install wizard's state is set via its settings keys (the reviewed `project.godot` carries `disable_install_*` keys as the working reference) — no editor interaction is required of the implementor. Trade-off: the wizard's interactive flow is bypassed in favor of recorded keys checked by SC-2's grep set.
3. Cherokee placeholder-neutral posture: the template is vendored as-is — its stock translations are template stock; the Mohegan content replacement is a later spec gated on the founding record's R-5/R-7/R-8. Trade-off: game-facing specs see template stock until the gated content spec lands.
4. The 2026-12-01 recomposition: this record's original scope split into **#4 (this baseline — first needed spec in the sequence)** and **#11 (the maze code port — sub-issue here)**. Grounds: the SC set partitioned into two disjoint verifiable sets (SC-1/SC-2/former-SC-6 verified against project + template wiring only; former SC-3/4/5 verified only against ported code), the bundle parked the former behind a pending dependency, and the scope was the union of two separate developer directives. Seams: `mukunum-akisuwok-mayuk/` layout, the template's autoload layer names, and the vendored-binary verification surface are the conventions #11 builds on; #11 lands after this baseline per the sequence. Trade-off: two numbers to shepherd instead of one, bought for independent delivery and verification.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim, plus the split order)
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — item 5 per the review's inventory: "maaacks_game_template — stock game template — menus, AppConfig/SceneLoader/music/UI-sound autoloads, translations; the project's autoload layer largely rides it (+ one custom PartySession autoload)".
- "add spec to upgrade code for godot 4.7+" (the port's origin — moved to #11 by the split)
- "split the ticket out into proper specs, revising the original to be the first needed spec in the sequence" (2026-12-01)
- Founding record context (#1, verbatim): "Implementation of the game (engine port, audio pipeline, dice/maze content) — later specs stage work from this record."

## 2. Not Included

- The maze code port (GDScript 1.x→2.x, scenes, resources, autoload rewiring, core-loop driver) — recorded as sub-issue #11, a split part sequenced after this baseline, not deferred work: one spec per deliverable (the 2026-12-01 split).
- Mohegan language-content replacement (word/audio) — governed by founding record #1's R-5 (entry-canon rule), R-7 (consultation register), R-8 (tribal-property gate); a later spec stages it on a verified base.
- Export presets (android/html5/tv — the 3.x source carries `export_presets*.cfg`) — desktop runtime only here; export targets are later surface.
- itch publishing — later release work.
- Any modification to the source repo `NumbersMaze.godot` — read-only reference; its files are inputs, never edits.
- Multiplayer/co-op work — no reviewed requirement calls for it (the review's item 6 `couch_party` was deliberately not in the developer's incorporation list).

## 3. Requirements

- **R-1.** `mukunum-akisuwok-mayuk/` SHALL be a Godot 4.7+ project: `project.godot` with `config_version=5`, features `PackedStringArray("4.7")`, a wired main scene, importable with zero errors by the vendored 4.7-stable binary (#8).
- **R-2.** `maaacks_game_template` SHALL be vendored in `mukunum-akisuwok-mayuk/addons/`, its install-procedure autoloads (AppConfig, SceneLoader, music controller, UI-sound controller) wired per the upstream install procedure, its plugin enabled, and its menus enabled and functional under 4.7.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `mukunum-akisuwok-mayuk/project.godot` declares `config_version=5` and features `("4.7")`; a headless import with the vendored binary completes with exit 0 | behavioral | run the vendored binary headless import/quit probe; parse exit code; grep features line |
| SC-2 | Template autoloads are wired and the maaacks plugin is enabled | structural | grep `project.godot`: the autoload block carries the AppConfig/SceneLoader/music-controller/UI-sound-controller entries; `editor_plugins/enabled` carries `addons/maaacks_game_template/plugin.cfg` |
| SC-3 | A template menu scene loads under the vendored binary | behavioral | headless launch probe of a menu scene path |
| SC-4 | `project.godot` carries a wired main scene: `application/run/main_scene` pointing at an existing in-project scene | structural | grep `project.godot` for the `application/run/main_scene` line; verify the referenced scene exists under `mukunum-akisuwok-mayuk/` |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #8 (binary + CLI provisioning) | vendored 4.7-stable binary the import probe and launch probe run under | satisfied (delivered: version-verified `4.7.stable.official.5b4e0cb0f` per merged PR #10, 2026-12-01) |
| maaacks upstream | template source — vendored copy reviewed in `catacomb-paws/my-game/addons/maaacks_game_template/` | satisfied (reviewed 2026-11-30) |
| #1 (founding record) | staging authority + content gates | satisfied (closed) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-4 |
| R-2 | SC-2, SC-3 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Template addon | vendor source (item 5) | `catacomb-paws/my-game/addons/maaacks_game_template/` | listed live 2026-11-30 (plugin enabled in reviewed project.godot; autoloads enumerated) |
| Reviewed project wiring | template integration reference | `catacomb-paws/my-game/project.godot` | read live 2026-11-30 (autoload set + plugin enablement + `disable_install_*` keys) |
| #8 (provisioning) | vendored binary deliverable | merged PR #10 (evidence section) | read live 2026-12-01: executed version check `4.7.stable.official.5b4e0cb0f` |
| Founding record | staging authority + content gates | `mukunum-akisuwok-mayuk#1` §§2,4 | read live 2026-11-30 |

## 8. Cost Frame

- SC-1: headless import/quit probe — minutes; skipping it leaves a `mukunum-akisuwok-mayuk/` that "exists" but whose portability claim is unevidenced — the baseline's entire purpose as the landing project.
- SC-2: grep set only — minutes; skipping it ships an unwired template (autoloads or plugin flag unverified) that surfaces as a dead launch, not as an import error.
- SC-3: one launch probe — minutes; skipping it ships a menu layer that may dead-end the game at first use.
- SC-4: one grep + existence check — minutes; skipping it leaves the project's launch wiring unevidenced — the entry point every launch target (probe, launcher #9, port #11) stages from.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Template assets/features the 4.7 importer rejects | the import reports the failure; the baseline converts or replaces the mechanism — never suppresses the import error | R-1 zero-fail bar |
| maaacks install wizard requires editor interaction | the wizard's state is set via its settings keys (the reviewed `project.godot` carries `disable_install_*` keys as the working reference) | R-2 upstream-install procedure |
| A template control path fails to load under 4.7 (removed control API) | the launch probe surfaces it; the failing path is converted per the 2.x control-API docs with behavior preserved | SC-3 probe + the §7 reviewed template wiring (2026-11-30) |

## 10. Completion gate

Every success criterion (SC-1 … SC-4) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
