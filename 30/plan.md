# [PLAN] Godot 3.x→4.7+ conversion — P3: physics + gameplay core loop

## 1. Goal

This plan implements the P3 spec ([#30](30/spec.md)): the gameplay layer migrates off the 3.x physics semantics the corpus still carries — the die-face collider reshape onto `RectangleShape2D.size` (the live-fatal `extents` throw site), the dead-value face-0 guard ([BITROT] #28's promotion), the `lock_rotation` replacement at both parked `RigidBody2D.mode` sites, and the empirical steering repair at both `angle_to_point` sites — and then evidences the whole core loop headlessly with an un-stubbed gdUnit loop driver (dice spawn → pickup → fireball detonation chains → challenge advance → exit-portal advance → GameSlot save → next level load). The P2 spine driver's `NoSpawnDieTracker` spawn stub retires. The migration-scan instrument gains the gameplay classes this cycle re-zeros, and the derived views re-derive. Deliverable surfaces: `mukunum-akisuwok-mayuk/` (nodes/player/enemies/gameplay code), `mukunum-akisuwok-mayuk/test/` (the direct-instance die suite + the loop driver; the stub retired), `scripts/check_p1_spine.py` (instrument extension), `docs/migration/roadmap.md` + root `ROADMAP.md` (derived views).

## 2. Execution surface

- Repo root: this repository (session `project_root`). Game project: the `mukunum-akisuwok-mayuk/` folder in the repo's working tree. Source sibling `NumbersMaze.godot` is a read-only 3.x parity reference (never modified).
- Branch: `feature/30-p3-physics-gameplay-loop` (created from trunk, verified at remote tip `6e34383` before creation). No commit lands on main.
- Engine: the vendored `.godotengine/Godot_v4.7-stable_linux.x86_64` binary. Headless resource import per the `godot` card (`--headless --import`) before first headless runs on a changed tree.
- Test harness: `scripts/run-tests.sh` — the committed headless gdUnit4 runner; suites live in `mukunum-akisuwok-mayuk/test/`, reports land under `mukunum-akisuwok-mayuk/reports/report_N/`. Suites follow the existing `GdUnitTestSuite` pattern (see `test/LevelSpineTest.gd` for the P2 boot pattern this cycle extends).
- Instruments: `scripts/check_p1_spine.py --migration-scan` (the committed migration-scan mode; this plan extends its class set with the gameplay classes) and `scripts/check_migration_doc.py` (the derivation checker, existing modes `--sc1 --sc2 --sc3 --prose --agents-surface`).
- Store: `.issues/` on its `issues-data` branch — the plan and audit artifacts of this ticket live there; code and docs land on the feature branch.

## 3. Items

Each item is atomic — one concern, independently verifiable, committable, revertable; item N's commit is item N+1's RED precondition.

### Item 1 — The migration-scan instrument's gameplay classes

- **Deliverable**: `scripts/check_p1_spine.py`'s `--migration-scan` mode gains these classes over the game corpus (`.gd` files, excluding `addons/` and `test/` where the class states otherwise): `shape-extents` (`.extents` member accesses on shape objects), `mode-character` (`RigidBody2D.mode`/`MODE_CHARACTER` references), `angle-form` (the `angle_to_point` call sites' inventory — reported, not failed: the sites' repaired form is asserted by the `steering-form` class), `steering-form` (both aim sites carrying the repaired call shape), `lock-rotation` (`lock_rotation =true` present at both parked sites — absent counts as a finding), `face-guard` (`set_die_face` carrying a value-0 guard before any texture load), `spawn-stub` (a `nextDie`-overriding stub class in `test/`), `apply-impulse-order` (2-arg `apply_impulse` calls with impulse first), `array-renames` (3.x-form Array/method renames: `remove(`-class survivors), `json-class` (`to_json`/`parse_json` survivors), `connect-style` (old-style non-Callable connects in the gameplay surface), `body-sites` (the corpus's body-check sites conformant with the P2-recorded TileMapLayer answer; zero `body is TileMap`-class checks corpus-wide). The existing `--fail-on <classes>` flag selects the new classes. A baseline-verify flag records the pre-migration inventory (the spec's named sites: the extents pair, the two angle sites, the two parked-mode comment blocks, the missing guard) as the RED reference.
- **RED**: the new classes do not exist — `--fail-on shape-extents` runs the existing mode with an unknown class name, which silently selects nothing (the mode's fail-filter matches no existing check) and exits 0; the new classes are neither counted nor fail-selectable while the live corpus still carries every named finding.
- **GREEN**: the classes land; unknown class names error out rather than silently select nothing; the live pre-migration tree reports exactly the recorded baseline inventory; every class is fail-selectable.
- **Tier marks**: no test file authored; instrument class = fact check (scripted scan).
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on shape-extents,mode-character,steering-form,lock-rotation,face-guard,spawn-stub,apply-impulse-order,array-renames,json-class,connect-style,body-sites` exits 1 on the pre-migration tree with all of the named classes non-zero (the baseline), and the runner exits cleanly on the unchanged existing modes.

### Item 2 — The die-face reshape + the face-0 guard (DieNode), with its direct-instance suite

- **Deliverable**: `mukunum-akisuwok-mayuk/nodes/DieNode.gd`'s `set_die_face`: (a) the face-0 guard first — when `value == 0` the function returns before any texture load or member access (no `d0.png` load, no null-texture `get_size()`, no color-branch work); (b) the reshape — the `shape.extents.x = size.x/2` / `shape.extents.y = size.y/2` pair replaced by a single full-size assignment `shape.size = size` (the 3.x half-size assignments describe a collider whose full size equals the texture size; the 4.x member carries that same full value — the effective collider is value-identical), followed by the unchanged `collider.shape=shape` and the modulate branch. The item's behavioral instrument is a gdUnit suite `mukunum-akisuwok-mayuk/test/DieFaceTest.gd` that instantiates `DieNode.tscn` directly (no level boot): (1) a d20 face (36×36 texture —≠ the scene stub's 30×30) asserts `collider.shape` is the script-assigned `RectangleShape2D` whose `size` equals the sprite texture's size, and asserts the modulate branch landed (the colour for the face's index); (2) a teardown cycle — a valid face set, then `value=0` (the explode/`_exit_tree` assignment route) — asserts `set_die_face` completes without any texture load attempt (the guard's no-load observation) and the node tears down without error. The suite is authored first against the unrepaired node and its RED captured; the code edit then turns both the suite and the item-1 scan classes green. One atomic item — one concern (the die face surface), one commit carrying both the edit and its authored suite.
- **RED**: two assertions fail against current behavior, both captured before the edit: the authored suite's cases fail against the pre-repair `DieNode` (the `extents` throw aborts `set_die_face` before the script-assigned shape and the modulate branch land — the scene's 30×30 stub is observed instead; and the face-0 teardown throws on the missing-asset load); and the item-1 scan reports `shape-extents` and `face-guard` non-zero under the baseline (both are named findings).
- **GREEN**: the guard and the reshape land; `shape-extents` and `face-guard` zero; the suite's assertions pass (the script-assigned 36×36 shape is observed, the modulate branch lands, face 0 completes without any texture load attempt).
- **Tier marks**: `test/DieFaceTest.gd` authored at `smoke` tier (default always-run, seconds-scale: two direct instantiations, no physics stepping). No other test authored.
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on shape-extents,face-guard` exits 0, and `bash scripts/run-tests.sh` exits 0 with the new suite reported (the RED run's captured output shows both assertions failing on the pre-repair code and the `extents` throw).

### Item 3 — The movement-mode and steering repairs

- **Deliverable**: (a) both parked mode sites land the recorded replacement: `player/Player.gd`'s `_ready` and `player/PlayerFireball.gd`'s `_ready` set `lock_rotation = true` on their `RigidBody2D`, and both P1 comment blocks (the commented `MODE_CHARACTER` lines with their P3-supersession prose) are deleted; (b) the steering repair — after an in-engine measurement of what `way_point.angle_to_point(global_position)` produces under the 4.x formula (ephemeral probe, recorded in the cycle report, not a test file), both sites (`Player.gd`'s move_to aim, `EnemySparklingFireball.gd`'s pathing steering) land the argument order that restores the 3.x aim-toward-the-waypoint semantics (the expected shape: `global_position.angle_to_point(way_point)`), preserving the impulse model untouched; (c) nothing else moves — no `CharacterBody2D` conversion, no freeze conversion, the movement model's impulse calls stay.
- **RED**: the item-1 scan reports `mode-character` non-zero (the comment blocks) with `lock-rotation` non-zero (members absent at both sites), and `steering-form` non-zero (both sites carry the unrepaired argument order).
- **GREEN**: `mode-character` zero; `lock-rotation` zero; `steering-form` zero; the measured direction claim stays for the loop driver's behavioral assert (item 4).
- **Tier marks**: no test file authored; the measurement is ephemeral (scratch observation, kept out of test files); instrument class = fact check (the scan).
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on mode-character,lock-rotation,steering-form` exits 0.

### Item 4 — The un-stubbed loop driver (the phase's behavioral instrument)

- **Deliverable**: a gdUnit driver suite `mukunum-akisuwok-mayuk/test/GameLoopTest.gd` extending the P2 spine driver's boot pattern with the World-facing advance wiring reproduced from `main/Main.tscn`'s `$World` subtree (`$World/LevelMap` + `$World/Player` instances) and a suite-provided Camera2D (supplied from outside World, as `main/Main.gd` does live), template-neutral (no menu path). The `NoSpawnDieTracker` stub in `test/LevelSpineTest.gd` retires: that suite boots against the real DieTracker (its spine scenarios already avoid die-contact traffic; if the retired stub surfaces the #28 crash in the spine suite's teardown, item 2's guard is the fix — no new stub is authored). Scenarios: (1) **die spawn** — through the real `addDie` flow with driver-controlled faces (a seeded DieTracker or explicit face assignment through the real path), asserting the spawned die's collider full `size` equals its texture size (SC-2); (2) **pickup** — a simulated-input `btn_x` press with a ray in range attaches a die; the DampedSpringJoint2D joint binds (node_a/node_b set) and the die carries into the player's items (SC-8); (3) **contact spin-lock** — the player driven against a wall keeps its rotation unchanged while its position moves under impulses (SC-4's behavioral half); (4) **steering direction** — the move_to scenario's impulse motion points toward the waypoint (driver-set mouse/waypoint) and the enemy's steering impulse accelerates toward its first waypoint (SC-5's behavioral half); (5) **explosion chains + challenge advance** — a fireball detonation chain collects/explodes dice, the summed chain values match the current challenge, and the tracker/LevelMap challenge-advance and score signals fire with the matching values (SC-9); (6) **exit-portal advance** — the player placed at the exit portal fires the portal flow, `next_level` writes the GameSlot file at its `user://` path with the advanced level/score (JSON content asserted), and the next level loads (SC-10); (7) **teardown clean** — a live level-teardown with dice in play completes without the face-0 crash (SC-3's live-path half). Input simulation uses the project's registered actions via the Input singleton (gdUnit action-press plumbing or direct `Input.action_press`/`parse_input_event` — implementation choice recorded in the suite doc).
- **RED**: the scenario-class gate carries no loop driver (the suite's absence is the failing fact — `bash scripts/run-tests.sh` reports no such suite), and the stub scan reports `test/LevelSpineTest.gd`'s `NoSpawnDieTracker` (item 1's `spawn-stub` class non-zero).
- **GREEN**: the suite authored and green through `scripts/run-tests.sh`; the stub retired (`spawn-stub` zero; the spine suite re-verified green against the real DieTracker under item 2's guard); every scenario's assertions pass headless.
- **Tier marks**: `test/GameLoopTest.gd` authored at `smoke` tier (default always-run — the scenarios are seeded, seconds-scale steps; no heavy tier exists in this plan). This suite is P5's anchor source: its loop-state asserts are recorded as the P3 seam in the SC-9/SC-10 evidence, not as a heavier test tier.
- **Instrument**: `bash scripts/run-tests.sh` exits 0 (all suites, un-stubbed) and `python3 scripts/check_p1_spine.py --migration-scan --fail-on spawn-stub,shape-extents,mode-character,steering-form,face-guard,array-renames,json-class,connect-style,apply-impulse-order,body-sites` exits 0.

### Item 5 — Derived-view re-derivation

- **Deliverable**: the record's derived-view surfaces re-derive at the cycle's close (the spec's R-8): `docs/migration/roadmap.md`'s progress markers (`P2 delivered`/#27 — the P2-closure drift repaired in this pass; `P3 selected`/#30), the phase graph's P3 ticket cell; root `ROADMAP.md`'s extracted rows (the #27 delivered row with PR #29, the staging line narrowed to P4–P5, this ticket's pending row) and its derived state claims (the narrative's `P2 selected` phrase re-derives to the delivered state, no selection claim against a closed ticket).
- **RED**: the checker is red on the pre-state — the P2 marker reads `selected` against the store's closed #27 (the recorded drift; the checker's current run exits 1 on the P2 marker divergence) and the roadmap rows predate this cycle's state.
- **GREEN**: markers, ticket cell, rows, and narrative claims re-derive in the same pass; the checker exits 0 across all modes; the root ROADMAP prose scan is clean.
- **Tier marks**: no test file authored; instrument class = fact check (the derivation checker's modes + the prose scan).
- **Instrument**: `python3 scripts/check_migration_doc.py --sc1 --sc2 --sc3 --prose` exits 0 and the scripted prose-state scan of root `ROADMAP.md` (the SC-11 instrument's scripted claim check) exits 0.

## 4. Dependency order

1 → 2 → 3 → 4 → 5. Reasons:
- **Item 1 first**: items 2–5's RED/GREEN run its classes; the instrument exists before any class flips (the #27 precedent: scan-asserted structural claims before behavioral runs).
- **Item 2 after item 1**: the item-2 RED runs the item-1 classes' baseline; the two RED assertions (suite cases + scan baseline) are captured before the edit turns both green. One atomic item: the suite is authored first, its RED captured, then the reshape/guard edit lands and both green in the item's single commit.
- **Item 3 after item 2**: the loop driver's contact/steering behavioral asserts (item 4) assume the die surface is repaired (the #28 guard) — the loop driver must run un-stubbed, which requires the guard first; the movement/steering repairs' scan classes flip before the driver exercises them behaviorally.
- **Item 4 after items 2 and 3**: every behavioral scenario rides the repaired die face and the landed movement/steering repairs; the stub retirement requires the guard. All structural classes are already zero — the driver exercises the delivered state, no interim state.
- **Item 5 last**: the derived views re-derive at the cycle's close, after the implementation facts exist for the checker to arbitrate (the #27 item-11 precedent).

No cycles: no item's RED or GREEN depends on a later item — item 2's suite is authored within the item itself (authored → RED captured → edit → GREEN), so both of its RED assertions precede its own GREEN.

## 5. Traceability

| Item | SC(s) |
|---|---|
| 1 (scan instrument extension) | SC-1, SC-6, SC-7 (vehicle also for the scan halves of SC-3, SC-4, SC-5) |
| 2 (die reshape + face-0 guard + direct-instance suite) | SC-1, SC-2, SC-3, SC-12 |
| 3 (movement mode + steering repairs) | SC-4, SC-5 |
| 4 (un-stubbed loop driver) | SC-2, SC-3, SC-4, SC-5, SC-6, SC-7, SC-8, SC-9, SC-10 |
| 5 (derived views) | SC-11 |

Every SC covered (SC-1: 1, 2; SC-2: 2, 4; SC-3: 2, 4; SC-4: 3, 4; SC-5: 3, 4; SC-6: 1, 4; SC-7: 1, 4; SC-8: 4; SC-9: 4; SC-10: 4; SC-11: 5; SC-12: 2); every item traces to at least one SC.

## 6. Verification summary

- **Authored tests (tiers)**: `test/DieFaceTest.gd` (`smoke`, item 2) and `test/GameLoopTest.gd` (`smoke`, item 4) — both ride the default always-run gate through `scripts/run-tests.sh`. No `pr-validation`, `regression`, or `heavy-regression` tests authored; no test exists outside this account.
- **Fact checks (scripted)**: the extended `check_p1_spine.py --migration-scan` classes verify SC-1's zero-classes, SC-3's guard/stub scans, SC-4's member/presence scans, SC-5's call-shape scan, SC-6's class re-zeros, SC-7's body-site scan; `check_migration_doc.py`'s modes + the root-ROADMAP prose scan verify SC-11.
- **Behavioral runs**: `test/DieFaceTest.gd` (SC-12, and the face-0 no-load case of SC-3) and `test/GameLoopTest.gd` (SC-2, SC-3 live-path, SC-4 contact, SC-5 direction, SC-8, SC-9, SC-10) ride `scripts/run-tests.sh` headlessly through the vendored binary; they run at cycle time and at PR-check (the same gate — no heavier tier exists in this plan).
- **Ephemeral observations**: item 3's in-engine steering measurement (scratch observation, kept out of test files; recorded as prose in the cycle report).
- **Recorded evidence**: the loop driver's loop-state claims (tracker accounting, challenge advance/score, saved slot content, next level load) are the P5 anchor source — asserted in `test/GameLoopTest.gd`, recorded in the ticket's evidence at the verify pass.

## 7. Status boundary

No STATUS fields or progress markers — implementation state lives in the pipeline; the issue's validation record owns measured history.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
