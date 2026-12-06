# [SPEC] Godot 3.x→4.7+ conversion defect — DieTracker in-play accounting excludes auto-renamed dice (4.x `add_child` rename)

## 1. Intent and Executive Summary

**Problem Statement.** The converted corpus's `DieTracker` accounting (`mukunum-akisuwok-mayuk/scripts/dice/DieTracker.gd` — the four selector loops in `in_play`, `in_play_count`, `has_in_play`, `in_play_set`) selects group dice by node-name pattern: `die.name == "DieNode" or die.name.begins_with("@DieNode@")`. That filter is the Godot 3.x shape: 3.x's `add_child` renamed a name-colliding child to `@<Name>@<n>` (scene-root-name based). Godot 4.x's `add_child` (official docs read live 2026-12-06) without `force_readable_name` assigns a dummy type-based `@` name — `@RigidBody2D@N` for a die — and never reproduces the 3.x name form, so every die after the first spawned through the real `addDie` flow (`itemsGroup.add_child(die)`) enters `Consts.GROUP_DICE` but fails the filter. Live-run evidence (#40's corridor traversal suite boot + spawns at level 16, 2026-12-06): three spawned dice — `name=@RigidBody2D@161 value=1 group=true`, `@RigidBody2D@162 value=20`, `@RigidBody2D@163 value=4` — while `dieTracker.in_play()` stayed fixed at `5` (only the first-named `DieNode` boot die is counted) and `has_in_play(20)` returned `false` with a value-20 die in the group. Consequence at corpus scale: die-budget pacing (`isDieTime`), the in-play cap (`max_die` gate), duplicate-face avoidance (`has_in_play` in `nextDie`), and challenge-total accounting (`getChallengeTotal` sums `in_play()`) all under-count every die beyond the first — the compiles-but-behaves-differently trap class the conversion's parity sweep targets. P1–P4's per-phase instruments passed because their scenarios drive the loop at level 1 with the single first-named die visible to the filter and lean on score/challenge signals, not multi-die accounting; the corridor port (P5's SC-1) is the first corpus instrument at multi-die scale, and the defect surfaced exactly where the port exists to find it.

**Root Cause / Motivation.** The 3.x name-suffix filter was ported verbatim from the read-only source (`NumbersMaze.godot/scripts/dice/DieTracker.gd:108` carries the identical filter) — where it worked because 3.x renamed colliding children `@<Name>@<n>`. Godot 4.x changed the rename basis (type-based, per `Node.add_child` docs), so the filter's premise lapsed; the corpus kept the premise-dependent code. Discovered 2026-12-06 during #40 item 1's RED/GREEN (the corridor traversal suite's tracker-accounting anchors failed); the triage of #40's finding routed the remediation decision to the developer, whose direction (2026-12-06: "files specs as needed and remediate defects found") selects this defect spec.

**Approach Chosen.** Rewrite the four selector loops to select dice through `Consts.GROUP_DICE` membership and `DieNode` class identity (`die is DieNode`) — the parity equivalent of 3.x accounting (every die in play counted), matching the group contract `addDie` already maintains. The alternatives examined are enumerated in the Alternatives Considered field below.

**Key Design Decisions.**
1. **Class identity over names.** The die inventory's real contract is the group (`add_to_group(Consts.GROUP_DICE)` in `addDie`) plus the `DieNode` class; 3.x's name filter was an approximation of that contract made necessary by 3.x's naming. Class selection states the contract directly. Trade-off: none within `DieTracker.gd` — bought for an accounting that no longer depends on engine naming behavior.
2. **The finding suite is the behavioral instrument.** The corridor traversal suite (#40's SC-1 family, currently RED on exactly these anchors) evidences the repair at multi-die scale; the committed level-1 suites are the no-regression instrument. Trade-off: two suites ride — bought for evidence at the scale where the defect lives.

**Alternatives Considered & Why Discarded.**
- *Re-naming spawned dice in `addDie` to readable `DieNode`-shaped names* — discarded: it re-engineers the spawn inventory (node names, ordering) to satisfy a legacy filter; the wider blast radius re-opens the delivered P3 surface for a defect whose surface is the accounting, not the flow.
- *Adding the 4.x dummy-name pattern (`@RigidBody2D@`) to the filter* — discarded: it re-couples the accounting to the engine's auto-name format — the same premise-dependence (engine naming behavior) that just lapsed; the next rename-shape change would re-break it.
- *Leaving the filter and restricting #40's corridor asserts to the first named die* — discarded: weakening the SC-1 anchors to pass them over a discovered break is prohibited by SC fidelity, and the anchors assert multi-die accounting by definition.

**User Intent / Original Prompt.** (verbatim, dated)
- "files specs as needed and remediate defects found" (2026-12-06 — the developer's direction selecting this defect record as the remediation route for #40's routed finding, and authorizing the repair's implementation)
- The developer's P5 authorization: "#40 approved for PR" (2026-12-06 — the cycle whose corridor port discovered the defect)

## 2. Not Included

- Any `addDie`/spawn-flow change (scene composition, node names, ordering) — the accounting is the defect surface, not the flow.
- Trap-table or sweep-report content — owned by #40's cycle; this record is the remediation the finding routed to.
- Changes to `GameLoopTest.gd`, the P3 anchors' assertions, or any other committed suite.
- Any `chained_explosions`/chain-accounting change — unaffected by the filter.

## 3. Requirements

- **R-1.** `DieTracker`'s in-play accounting (`in_play`, `in_play_count`, `has_in_play`, `in_play_set`) SHALL select dice through `Consts.GROUP_DICE` membership and `DieNode` class identity — no node-name pattern matching in the accounting.
- **R-2.** At multi-die scale (≥ 2 dice in play through the real `addDie` flow), the tracker SHALL account every die: `in_play()` equals the sum of all in-play die values, `in_play_count()` equals the count, and `has_in_play(v)` is true for any in-play face `v`.
- **R-3.** The committed loop suites' delivered anchors SHALL stay green against the repaired tracker.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | The corridor traversal suite's tracker-accounting scenario runs green: ≥ 2 dice in play via real `addDie`, `in_play()` equals their summed values, `in_play_count()` equals their count, `has_in_play()` matches a spawned face | behavioral | the gdUnit corridor suite through `bash scripts/run-tests.sh`, exit 0 |
| SC-2 | Zero name-pattern dice selection remains in `DieTracker.gd`; the four accounting methods select on group membership + class identity | structural | referent grep over `scripts/dice/DieTracker.gd` for the name-suffix patterns (`"@DieNode@"`, `name == "DieNode"`), zero matches, exit 0 |
| SC-3 | The committed suites the P3 anchors ride (`GameLoopTest`, `DieFaceTest`, `P4WiredLoopProbe`) run green against the repaired tracker | behavioral | `bash scripts/run-tests.sh`, exit 0 |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| #40 (P5 corridor port) | the finding that routed the remediation here; the corridor suite is SC-1's instrument | open (its item 1 held on this record's repair) |
| #30 (P3 core loop, delivered) | the delivered `DieTracker`/`addDie` surfaces this record repairs | satisfied |
| Godot 4.7 `Node.add_child` docs | the docs-verified rename behavior establishing the root cause | verified live 2026-12-06 |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-2 |
| R-2 | SC-1 |
| R-3 | SC-3 |

Every requirement traces to at least one SC; every SC traces to at least one requirement — no orphans in either direction.

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Godot 4.7 `Node.add_child` docs (dummy `@` names; readable renames use type/number, never the 3.x scene-name form) | official docs | docs.godotengine.org/en/stable/classes/class_node.html | read live 2026-12-06 |
| The finding record (live-run evidence, root cause, re-evaluation verdict) | store artifact | `.issues/40/audit/finding-20261206-tracker-name-accounting.md` | written live 2026-12-06 |
| 3.x parity source — the filter's origin | read-only sibling | `NumbersMaze.godot/scripts/dice/DieTracker.gd:105–131` | read live 2026-12-06 |
| The converted tracker + spawn flow | game code | `mukunum-akisuwok-mayuk/scripts/dice/DieTracker.gd:105–131`, `mukunum-akisuwok-mayuk/levels/LevelMap.gd:114–138` (`addDie`) | read live 2026-12-06 |
| The finding suite's failing output | test evidence | `mukunum-akisuwok-mayuk/reports/report_69/results.xml` + run output (DIAG lines, 2026-12-06) | executed live 2026-12-06 |

## 8. Cost Frame

- **SC-1** (corridor accounting green): acting — the suite's anchors become satisfiable and the die economy is accounted at scale; skipping — the core loop's pacing/cap/matching stays broken beyond the first die on every level.
- **SC-2** (class-based selection): acting — one-file selector rewrite; skipping — the accounting keeps its dependency on engine naming behavior.
- **SC-3** (no regression): acting — the committed suite run; skipping — a delivered level-1 anchor could silently regress.

## 9. Edge Cases

- **Condition**: a die is freed mid-accounting (teardown with dice in play). **Expected behavior**: group iteration skips freed nodes (the group read happens before teardown in the live flow; the P3 live-teardown anchor re-verifies). **Resolution**: SC-3's runner output is the evidence.
- **Condition**: another group member is not a `DieNode` (future group additions). **Expected behavior**: class selection excludes it from accounting exactly as the 3.x filter's intent did. **Resolution**: stated here; no assert depends on a non-die group member existing.

## 10. Completion gate

All three success criteria pass before the deliverable is complete; the repair rides #40's branch and PR (the authorization scope the developer's remediation directive covers), closing this record with the cycle.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)
