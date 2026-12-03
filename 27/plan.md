# [PLAN] Godot 3.x→4.7+ conversion — P2: level spine — TileSet rebuild + TileMapLayer migration

## 1. Goal

This plan implements the P2 spec ([#27](../27/spec.md)): the corpus's level spine migrates off the deprecated `TileMap` node onto `TileMapLayer` — the scene nodes re-point, the map-API code resolves through the delivered TileSet's `tile_size`, the nine provisional `set_cell` sites re-point under a recorded tile-id mapping, both live half-cell-offset sites die under the 4.x center semantics, the 3.x `collision_mask = 0` intent bakes into the TileSet's physics layer, the collision-body identity probe records its in-engine answer, and the derived-view surfaces re-derive with the checker green. Deliverable surfaces: `mukunum-akisuwok-mayuk/` (levels scenes + the map-API code), `scripts/check_p1_spine.py` and `scripts/check_migration_doc.py` (instrument extensions), `test/` (the probe and the level-spine driver), `.issues/27/evidence/` (the recorded answer + the mapping table), `docs/migration/roadmap.md` + root `ROADMAP.md` (derived views).

## 2. Execution surface

- Repo root: this repository (session `project_root`). Game project: the `mukunum-akisuwok-mayuk/` folder in the repo's working tree. Source sibling `~/git/NumbersMaze.godot` is read-only (the 3.x parity reference; never modified).
- Branch: a feature branch created before item 1's first edit per the `git-workflow-branch` card (branch naming per that card at creation time; trunk-freshness verified live then). No commit lands on the trunk-identified primary branch.
- Engine: the vendored `.godotengine/Godot_v4.7-stable_linux.x86_64` (4.7.stable.official.5b4e0cb0f). Headless resource import per the `godot` card (`--headless --import` against the project directory) before first headless runs on a fresh tree.
- Test harness: `scripts/run-tests.sh` — the committed headless gdUnit4 runner (drives the vendored binary through the vendored gdUnit4 addon, v6.2.0); reports land under `mukunum-akisuwok-mayuk/reports/report_N/`. Suites live in `mukunum-akisuwok-mayuk/test/` and follow the existing `GdUnitTestSuite` pattern.
- Instruments: `scripts/check_p1_spine.py` (the committed P1 instrument runner — this plan extends it with the migration-scan mode) and `scripts/check_migration_doc.py` (the derivation checker — this plan adds the prose-state scan mode in item 11).
- Store: `.issues/` on its `issues-data` branch — the evidence and audit artifacts of this ticket live there; code and docs land on the feature branch.

## 3. Items

Each item is atomic — one concern, independently verifiable, committable, revertable; item N's commit is item N+1's RED precondition.

### Item 1 — The migration-scan instrument

- **Deliverable**: `scripts/check_p1_spine.py` gains a `--migration-scan` mode that sweeps the game corpus (`.gd` files + `levels/*.tscn`, excluding `addons/` and the `themes/*.tres` editor-icon row the P1 residue scan attributes to P4) and reports a per-class finding count: `tilemap-scene-rows` (`type="TileMap"` rows), `map-code-refs` (TileMap-class references: typed declarations, `is` checks, class-typed parameters), `node-collision-rows` (node-level collision layer/mask rows on map scenes), `deprecated-scene-rows` (3.x-only rows carried on map nodes, such as `cell_size =`/`format =`), `deprecated-members` (`.cell_size` reads on map variables), `layer-arg-setcell` (layer-argument `set_cell` call shapes), `half-cell-offsets` (`cell_size/2` shift patterns), `physics-mask` (the TileSet's `physics_layer_0/collision_mask` row present — absent counts as a finding), `collision-evidence` (the probe answer recorded), `mapping-evidence` (the tile-id table recorded and covering every id the paint flow uses), `body-sites` (the corpus's body-check conformance against the recorded answer), `code-mapping-match` (the code-side lookup matching the recorded table). Each class's findings are counts; a `--fail-on <classes>` flag exits 1 when a named class is non-zero, and a `--verify-baseline` flag exits 0 when the report matches the recorded pre-migration expectation table (the scan's own live inventory of the corpus at this cycle's start — its `deprecated-scene-rows` entries named in the table: the typed node's `cell_size`/`format` rows in `levels/Tiles1.tscn` and the map instance's dead quadrant override in `levels/LevelMap.tscn` — cross-checked against the P1 residue scan's recorded counts for the classes that scan carries and against the spec's named sites).
- **RED**: the mode does not exist — `python3 scripts/check_p1_spine.py --migration-scan` fails with an unrecognized-flag error (the runner's current surface carries no such mode).
- **GREEN**: the mode, the class set, the baseline expectation table, and both flags land; the live tree reports exactly the recorded baseline — the scan's own pre-migration inventory counts, with the P1 residue scan's counts and the spec's named sites agreeing on every class they carry and the table's named scene-row entries covering the rest.
- **Tier marks**: no test file authored; instrument class = fact check (scripted scan) against a recorded baseline.
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --verify-baseline` exits 0.

### Item 2 — Mask-0 intent relocation (TileSet physics layer)

- **Deliverable**: `mukunum-akisuwok-mayuk/levels/Tiles1.tscn`'s TileSet sub-resource gains `physics_layer_0/collision_mask = 0` beside the delivered `physics_layer_0/collision_layer = 1`; no other TileSet change.
- **RED**: the scan reports the mask row absent — `--migration-scan --fail-on physics-mask` exits 1.
- **GREEN**: the row added; the physics class flips to zero; the TileSet's other recorded rows unchanged.
- **Tier marks**: no test file authored; instrument class = fact check (the scan's physics class, a file-fact criterion).
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on physics-mask` exits 0.

### Item 3 — Scene node migration

- **Deliverable**: `mukunum-akisuwok-mayuk/levels/Tiles1.tscn`'s map node becomes `type="TileMapLayer"` (the 3.x-only node rows it carries drop; the node name and the `tile_set` binding stay), and `mukunum-akisuwok-mayuk/levels/LevelMap.tscn`'s instance drops the dead node-level `collision_mask = 0` row (the intent carried by item 2) and the dead 3.x-era `cell_quadrant_size` override (the member name died at the engine's 4.2→4.3 rename — the research card's recorded API fact; the row is inert in the delivered corpus, so dropping it preserves the delivered state exactly, and no rename substitutes for it: the spec carries no criterion naming a quadrant rendering value).
- **RED**: the scan's scene classes carry findings — `--migration-scan --fail-on tilemap-scene-rows,node-collision-rows,deprecated-scene-rows` exits 1 (the typed row, the dead mask row, and the 3.x-only scene rows — including the dead quadrant override — are in the baseline).
- **GREEN**: both scenes re-pointed; those scene classes zero; a headless resource import reloads the project clean.
- **Tier marks**: no test file authored; instrument classes = fact check (the scan) + a headless import run (the `godot` card's `--headless --import`, exit 0).
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on tilemap-scene-rows,node-collision-rows,deprecated-scene-rows` exits 0, and the vendored binary's `--headless --import` over the project directory exits 0.

### Item 4 — Collision-body identity probe and body-check re-pointing

- **Deliverable**: a gdUnit probe suite `mukunum-akisuwok-mayuk/test/CollisionBodyProbeTest.gd` boots a migrated map scene headless, paints a wall cell directly on the layer (a delivered source id whose TileData carries physics polygons), drives a body into it, and records what the collision reporting surface carries (the collider's node class — the docs-gap answer, the 4.5 physics-chunking note respected). The measured answer records as `.issues/27/evidence/collision-body-identity.md` (the answer node type + the recorded scenario), and the suite asserts the live answer equals the recorded one. The corpus's two `body is` sites (`nodes/DieNode.gd`, `enemies/EnemySparklingFireball.gd` — the sites the spec's R-5 names) re-point per the recorded answer; no assumed wording.
- **RED**: the scan reports the probe answer unrecorded and the body-check sites non-conformant — `--migration-scan --fail-on collision-evidence,body-sites` exits 1 (no evidence file exists; the sites carry the deprecated-class wording).
- **GREEN**: the probe run recorded the measured answer; the evidence file written; the two sites carry the recorded form; the scan classes zero.
- **Tier marks**: `test/CollisionBodyProbeTest.gd` authored at `smoke` tier (default always-run, seconds-scale: one scene boot + one contact step).
- **Instrument**: `bash scripts/run-tests.sh` exits 0 (the default gate including the probe suite) and `python3 scripts/check_p1_spine.py --migration-scan --fail-on collision-evidence,body-sites` exits 0.

### Item 5 — Tile-id mapping table (the recorded vocabulary)

- **Deliverable**: `.issues/27/evidence/tile-id-mapping.md` — the table mapping the painter's inventory (the wall-shape ids the paint flow derives from the wall bitmask, the border ids, and the corner ids — the 24 ids `LevelMap.gd`'s painting flow uses) onto the delivered TileSet's `(source_id, atlas_coords, alternative_tile)` triples, derived exhaustively from the recorded TileSet rows (each atlas source's base tile and its alternative variants) against the paint flow and the 3.x sibling's painting semantics; the derivation procedure and its provenance stated in the table (the P3-facing read R-7 names).
- **RED**: the scan reports the mapping unrecorded — `--migration-scan --fail-on mapping-evidence` exits 1 (no evidence table exists).
- **GREEN**: the table recorded, covering every id the paint flow uses (resolved exhaustively — no id silently mapped); the mapping-evidence class zero. (The code-side lookup is item 9's; the class pair keeps them independently checkable.)
- **Tier marks**: no test file authored; instrument class = fact check.
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on mapping-evidence` exits 0.

### Item 6 — Offset deletion (both live sites)

- **Deliverable**: the two half-cell-offset sites die: the portal pair `LevelMap.gd` carries (the `+= cell_size/2` lines plus the stale top-left-corner comment — the spec's R-4 names the sites) deleted so portals append `map_to_local`'s center directly, and the pathing waypoint shift `PathFinder.gd` carries deleted so waypoints append `map_to_local`'s center directly. The PathFinder constructor's cell-size contract stays intact (item 8 re-points its input per the spec's R-3 letter).
- **RED**: the scan's offset class reports both patterns — `--migration-scan --fail-on half-cell-offsets` exits 1.
- **GREEN**: both sites deleted; the offset class zero.
- **Tier marks**: no test file authored; the portal centering is behaviorally asserted by item 10 (SC-5's behavioral half); the waypoint deletion verifies structurally (this item's scan class, per the spec's SC-5 instrument — only the portal assertion is behavioral).
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on half-cell-offsets` exits 0.

### Item 7 — Typed-reference migration

- **Deliverable**: the corpus's map-node typed references re-type onto `TileMapLayer`: the level map's `@onready` reference in `levels/LevelMap.gd`, the two map-node references the spec's inventory names in `main/World.gd` and `misc/TestScene.gd`, and `scripts/maze/PathFinder.gd`'s typed map parameter (`get_world_path`) — the node path strings stay (the node name is unchanged by item 3).
- **RED**: the scan's code-reference class reports the typed declarations — `--migration-scan --fail-on map-code-refs` exits 1.
- **GREEN**: all four sites carry the `TileMapLayer` typing; the class zero.
- **Tier marks**: no test file authored; instrument class = fact check.
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on map-code-refs` exits 0.

### Item 8 — Map-API members onto the TileSet's tile_size

- **Deliverable**: the surviving `.cell_size` reads the spec's R-3 names resolve through the TileSet's `tile_size`: the PathFinder construction input feeds `map.tile_set.tile_size`, and the backdrop sizing rides the same source; no deprecated-exclusive member read remains on the migrated map variables.
- **RED**: the scan's member class reports the reads — `--migration-scan --fail-on deprecated-members` exits 1 (the PathFinder-construction read and the backdrop-sizing reads the spec's R-3 names are in the baseline; the offset-site reads died with item 6).
- **GREEN**: the reads resolve through `tile_set.tile_size`; the class zero.
- **Tier marks**: no test file authored; instrument class = fact check. (The runtime-fatality fix this item performs is exercised by item 10's driver run — the paint flow executes then.)
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on deprecated-members` exits 0.

### Item 9 — set_cell re-pointing under the recorded mapping

- **Deliverable**: the nine provisional `set_cell` sites re-point onto the `TileMapLayer` signature (no layer argument) per the item-5 table: the border and corner sites carry their mapped `(source_id, atlas_coords, alternative_tile)` literals, the maze-paint site resolves the wall-bitmask id through a code-side lookup whose entries match the recorded table (the scan's `code-mapping-match` class is the drift guard).
- **RED**: the signature class reports the nine layer-arg sites and the mapping-match class reports the absent lookup — `--migration-scan --fail-on layer-arg-setcell,code-mapping-match` exits 1.
- **GREEN**: all sites on the layer-free signature; the lookup matches the recorded table; both classes zero.
- **Tier marks**: no test file authored; instrument classes = fact checks. (The painted-output parity is item 10's behavioral claim.)
- **Instrument**: `python3 scripts/check_p1_spine.py --migration-scan --fail-on layer-arg-setcell,code-mapping-match` exits 0.

### Item 10 — The migrated-spine driver (behavioral evidence)

- **Deliverable**: a gdUnit driver suite `mukunum-akisuwok-mayuk/test/LevelSpineTest.gd` with three scenarios over the migrated spine: (1) paint parity — a deterministic generated level (the generator is seed-deterministic per its recorded API) paints through the migrated layer, and the painted cell inventory (coordinates and per-cell `(source_id, atlas_coords, alternative_tile)`) matches the expectation the recorded mapping and the 3.x painting semantics derive; (2) wall contact — a RigidBody2D driven into the painted maze reports contact against the layer's wall-cell physics under the migrated TileSet; (3) portal centers — a level's portal world positions equal `map_to_local` of their cells (the center).
- **RED**: the default gate carries no level-spine driver — `bash scripts/run-tests.sh` reports no such suite (the suite's absence is the failing fact).
- **GREEN**: the suite authored; the default run carries and passes the three scenarios headless.
- **Tier marks**: `test/LevelSpineTest.gd` authored at `smoke` tier (default always-run, seconds-scale: one seeded level boot + one contact step + one portal set assert). No heavy-tier tests authored.
- **Instrument**: `bash scripts/run-tests.sh` exits 0 with the three scenarios reported.

### Item 11 — Derived-view re-derivation

- **Deliverable**: the record's derived-view surfaces re-derive at the cycle's close (the spec's R-8): `docs/migration/roadmap.md`'s progress markers (P1 `delivered`/#11 — the closure drift repaired in this pass — and P2 `selected`/#27) and the phase graph's P2 ticket cell; root `ROADMAP.md`'s extracted rows (the #11 delivered row, the staging line narrowed to P3–P5, this ticket's row) and its derived state claims (the narrative's phase-selection phrase re-derives to the closed state); `scripts/check_migration_doc.py` gains the prose-state scan mode the spec's SC-8 instrument names.
- **RED**: the checker is red on the pre-state (the P1 marker reads `selected` against the store's closed #11 — the recorded drift) and the prose-state mode does not exist.
- **GREEN**: the rows and claims re-derive in the same pass; the checker exits 0 across all modes including the prose-state scan.
- **Tier marks**: no test file authored; instrument class = fact check (the derivation checker's modes).
- **Instrument**: `python3 scripts/check_migration_doc.py --sc1 --sc2 --sc3 --prose` exits 0 (the mode set the item's GREEN completes).

### Item 12 — AGENTS.md engine-tooling routes (SC-9)

- **Deliverable**: the project root `AGENTS.md`'s "Build and check commands" section gains the four engine-tooling routes the engine directory doc declares: `scripts/provision-godot.sh` (idempotent engine CLI provisioning), `./launch.sh` (the #9 engine launcher), `scripts/run-tests.sh` (the gdUnit4 headless harness), and `.tools/gdmcp/bin/gdmcp` (the gdmcp-primary engine interaction path per the 2026-11-30 developer ruling recorded in `docs/godotengine-directory.md`).
- **RED**: the checker's `--agents-surface` mode does not exist and the routes are absent from `AGENTS.md` — `python3 scripts/check_migration_doc.py --agents-surface` fails.
- **GREEN**: the four route lines + the gdmcp-primary statement land in `AGENTS.md`; the mode exits 0.
- **Tier marks**: no test file authored; instrument class = fact check (the `--agents-surface` grep mode).
- **Instrument**: `python3 scripts/check_migration_doc.py --agents-surface` exits 0.

## 4. Dependency order

1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12; item 12 is independent of
items 1–11 (its surface is the repo root's agent instructions) and may interleave
at any point; reason for its position: the routes belong on the record before
any later session's engine work. Each step's reason:

- **Item 1 first**: every later item's RED/GREEN runs the scan's classes; the instrument exists before any class flips.
- **Item 2 before item 3**: the mask intent is carried into the TileSet physics layer before the dead instance carrier's deletion — parity-first (the spec's mask edge case: any other read of the intent surfaces in the driver run before it can pass).
- **Item 3 before item 4**: the probe boots a migrated map scene; the typed references (item 7) bind the migrated node type.
- **Item 4 after item 3**: the probe's measured answer governs the body-check re-pointing (the spec's R-5 order: recorded before P3 consumes it — and recorded before the corpus's own sites re-point here).
- **Item 5 before item 9**: the set_cell re-pointing consumes the recorded table.
- **Item 6 before item 8**: the offset deletion removes the offset-site reads, so item 8's member class scopes exactly the surviving reads the spec's R-3 names.
- **Item 7 before item 9**: the set_cell sites re-point onto a migrated-typed receiver.
- **Items 8 and 9 complete the structural classes** before item 10's behavioral run exercises the final flow.
- **Item 10 after all structural items**: the three behavioral asserts test the migrated spine as delivered — no interim state.
- **Item 11 last**: the derived views re-derive at the cycle's close (the spec's R-8 timing), after the implementation facts exist for the checker to arbitrate.

No cycles: no item's RED or GREEN depends on a later item.

## 5. Traceability

| Item | SC(s) |
|---|---|
| 1 (scan instrument) | SC-1 (structural check vehicle for SC-2, SC-5, SC-6, SC-7 too) |
| 2 (mask → physics layer) | SC-7 |
| 3 (scene node migration) | SC-1, SC-7 |
| 4 (probe + body sites) | SC-6 |
| 5 (mapping table) | SC-2 |
| 6 (offset deletion) | SC-5 |
| 7 (typed references) | SC-1 |
| 8 (map-API members) | SC-1, SC-3 |
| 9 (set_cell re-pointing) | SC-2, SC-3 |
| 10 (level-spine driver) | SC-3, SC-4, SC-5 |
| 11 (derived views) | SC-8 |
| 12 (AGENTS.md engine routes) | SC-9 |

Every SC covered (SC-1: items 1, 3, 7, 8; SC-2: 5, 9; SC-3: 8, 9, 10; SC-4: 10; SC-5: 6, 10; SC-6: 4; SC-7: 2, 3; SC-8: 11; SC-9: 12); every item traces to at least one SC.

## 6. Verification summary

- **Authored tests (tiers)**: `test/CollisionBodyProbeTest.gd` (`smoke`, item 4) and `test/LevelSpineTest.gd` (`smoke`, item 10) — both ride the default always-run gate through `scripts/run-tests.sh`. No `pr-validation`, `regression`, or `heavy-regression` tests authored; no test exists outside this account.
- **Fact checks (scripted)**: the extended `check_p1_spine.py --migration-scan` classes verify the structural claims (SC-1's zero classes, SC-2's table/signature/lookup checks, SC-5's deleted-lines scan, SC-6's site conformance, SC-7's TileSet/scene parse); `check_migration_doc.py`'s modes verify SC-8; the headless import verifies scene loadability (item 3).
- **Behavioral runs**: item 10's driver run (the SC-3 painted-output parity, SC-4 wall contact, SC-5 portal centers) and item 4's probe run ride `scripts/run-tests.sh` headlessly through the vendored binary; these run at cycle time and at PR-check (the same default smoke gate — no heavyweight tier exists in this plan).
- **Recorded evidence (not dispatch outputs)**: `.issues/27/evidence/collision-body-identity.md` (item 4's measured answer) and `.issues/27/evidence/tile-id-mapping.md` (item 5's recorded table) — the ticket's evidence artifacts P3 consumes.

🤖 Co-authored with AI: OpenCode (ollama-cloud/glm-5.3-flash)

## 7. Mid-cycle re-evaluation record (verify pass, 2026-12-03)

- Fresh-context verify verdict: PASS on SC-1..SC-9; one S3 finding — the item-10
  instrument literally required the suite gate to exit 0 while gdUnit's orphan
  warning (3 leaked nodes: the driver's non-auto_freed contact body + one
  pre-existing `Challenges` tree orphan per `generate()` boot) produced exit 101.
- Remediation, not amendment: the driver's body is auto_freed; the pre-existing
  orphan is fixed in the delivered line — `LevelMap.gd` parents the
  `Challenges` data node (`implements-tree-neutral`, the live game leaked it the
  same way). Post-remediation `bash scripts/run-tests.sh` exits 0, 9/9 cases,
  0 orphans. The plan's item-10 instrument wording ("exits 0") is now met as
  written; no wording amendment needed.
- Also recorded: the gdUnit orphan-detection detail collection
  (`collect_orphan_node_details`) identified the leak class.
