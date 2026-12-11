# Godot 3.x→4.8+ conversion — migration roadmap

The Cherokee Numbers Maze port's **design of record**: the conversion from the
Godot 3.x source (`NumbersMaze.godot`, read-only sibling; its files are inputs,
never edits) to Godot 4.8+ code inside `mukunum-akisuwok-mayuk/`, decomposed
into spec'ed phases so no session swallows the corpus. Tickets own
authorization and completion; this document designs the sequence. Companion
derived views: the issue store's own `.issues/` records and the root
`ROADMAP.md` staged-work ladder.

Evidence base: the live-verified 4.7 API dossier (historical, delivered at the port's 4.7 generation) — research card
`godot-3to4-migration-20261202.yaml` in the issue store's `research-cards/`
(on the repo's `issues-data` store branch; docs stable line = Godot 4.7;
verified 2026-12-02) — and the 3.x corpus inventory behind port ticket #11.

## Target state

The game runs as 4.8+ code in `mukunum-akisuwok-mayuk/` on the maaacks template
scaffold: a GDScript 2.x corpus with zero 1.x-only surface; the level map
riding `TileMapLayer` over a rebuilt 4.x TileSet; physics bodies with current
4.x semantics (no removed `MODE_*`, current contact-signal shapes); menus, HUD
and fonts riding the template's surfaces (CherokeeHandone rebuilt as
`FontFile`); music/UI-sound controllers and AppConfig ownership per the map
below; save slots on `FileAccess` + `JSON`; the core loop (maze traversal →
die pickup → explosion chains → challenge completion → larger level) executed
and asserted by the #3 harness driver, with the template path probed by a real
menu→game→back launch. Gameplay parity with the 3.x source everywhere except
where a documented conversion changes it.

## Workflow contract

**Rolling and top-down.** One point at a time: select a roadmap point → spec
that point against the **live codebase as it then stands** → pipeline gates →
implement → close → return here and select the next point. No phase spec is
written before its point is selected — later phases inherit facts earlier
phases resolve (the converter's true residue, the `TileMapLayer` collision-body
identity answer). Each point = one spec = one approval = one implementation
cycle.

## Phase graph

| Point | Work | Ticket |
|---|---|---|
| P0 | this roadmap document (design of record) | #24 |
| P1 | ingest + conversion spine | #11 (the port record, revised into this ticket at selection 2026-12-03) |
| P2 | level spine — TileSet rebuild + TileMapLayer migration | #27 (delivered 2026-12-03, PR #29) |
| P3 | physics + gameplay core loop | #30 (delivered 2026-12-03) |
| P4 | presentation + template wiring | #33 (delivered 2026-12-04, PR #35) |
| P5 | harness completion + parity regression | #40 (delivered — PR #42 merged 2026-12-06) |

Downstream dependencies recorded by the port's own dependency table: #4
(baseline + template autoload layer), #3 (gdUnit4 harness surface), #8
(vendored 4.8-stable binary + CLI), #18 (game-folder naming default — P1's
landing locations inherit its contract).

### P0 — migration roadmap document (this deliverable)

- **Scope**: author this document; add the derived rows to root `ROADMAP.md`
  under its store-first contract.
- **Seams**: owns the design half every later point's spec cites.
- **Exit evidence**: SC-1/SC-2/SC-3 instruments of ticket #24 green.

### P1 — ingest + conversion spine

- **Scope**: land the 3.x corpus into `mukunum-akisuwok-mayuk/` (locations
  per #18's naming contract); run the official CLI converter (`--convert-3to4`
  after `--validate-conversion-3to4` dry-run) on a scratch copy, learn what
  4.7 actually loads; migrate `project.godot` (config_version, settings keys —
  the manual ones the converter provably skips: stretch `2d`→`canvas_items`,
  fullscreen→mode enum, pixel-snap keys, dropped keys); migrate the input map
  (converter-migrated serialization + deadzone defaults); regenerate imports
  (`--headless --import`); scene-format upgrade (3.x `format=2` loads, re-saves
  upgraded); the four game autoloads (dieTracker, consts, numberAudio,
  PackedScenes) register beside the template's four with the registration
  probe in the exit evidence.
- **Seams**: the converted corpus is P2–P4's input; the residue-scan report is
  P2–P4's rename-fix checklist; the autoload order freezes the P1 registration
  shape P4 wires around.
- **Exit evidence**: zero-fail headless import logs; validated converter run +
  residue scan recorded; autoload-registration probe passes; settings-mapping
  check green.

### P2 — level spine — TileSet rebuild + TileMapLayer migration

- **Scope**: the deterministic TileSet builder — parse the 3.x `Tiles1.tscn`
  TileSet (24 single-tile `tile_mode=0` entries on `tiles-3.png`, per-tile
  `ConvexPolygonShape2D` wall collision, 128×128 cells) and emit a 4.x TileSet
  (`TileSetAtlasSource`, physics layer carrying collision layer/mask, per-tile
  polygons via `TileData`); migrate the map node `TileMap`→`TileMapLayer`
  (the modernization mandate's headliner — see [BITROT] #23); re-point the
  maze-painting code (`set_cell`, `local_to_map`/`map_to_local` — center
  semantics, delete the +½-cell offsets); run the collision-body identity
  probe (what node the signals report for `TileMapLayer` cells — the docs gap
  the research card records) and record the answer before P3 writes any
  `body is` check.
- **Seams**: the TileSet builder output and the collision-identity probe
  result are P3 inputs; the rebuilt TileSet bakes the 3.x `collision_mask=0`
  node override's intent into its physics layer.
- **Exit evidence**: driver paints a generated maze level headlessly; walls
  collide with a rigid body; portals land at cell centers under `map_to_local`
  semantics; probe answer recorded.

### P3 — physics + gameplay core loop

- **Scope**: player movement off the removed `MODE_CHARACTER` (the
  freeze/`lock_rotation` vs `CharacterBody2D` design decision recorded in this
  point's spec); dice behaviors (shape `extents`→`size` halving, explosion
  chains, masses/DampedSpringJoint2D pickups); enemies + pathing
  (`angle_to_point` flip on steering, `remove_at`/`is_empty` renames, current
  contact-signal shapes); challenges/DieTracker; `body is` checks per P2's
  probe answer; `apply_impulse` argument-order fixes.
- **Seams**: core-loop state assertions written here become P5's regression
  anchors; P2's collision identity decides the wall-check wording.
- **Exit evidence**: harness run executes the loop — die pickup matching the
  level challenge, exploding collected dice, challenge completed, level
  advances.

### P4 — presentation + template wiring

- **Scope**: HUD/menus onto the template framework (rect→`size`/`position`
  Control renames by enum name, never numeric); fonts rebuilt as
  `FontFile`/`FontVariation` from the CherokeeHandone .ttf (3.x DynamicFont
  .tres treated as non-portable); theme strategy — ride the template theme +
  game fonts; the 11k-line editor-icon theme is not ported; music
  (game-owned per-level track list; template controller owns the bus
  relationship), UI-sound controller, audio buses; save slots on
  `FileAccess`/`JSON` (`to_json`/`parse_json` manual renames); scene flow —
  game's `Main.tscn` as the loaded game scene behind the template's
  `main_menu` entry, SceneLoader flow, FadeOutIn as in-game transitions.
- **Seams**: the wired template path is P5's launch-probe material; P2/P3
  behavior stays untouched.
- **Exit evidence**: menus reach a play session; the loop runs with HUD clean
  under the vendored binary.

### P4 residue — menu-system takeover (#43, 2026-12-07)

P4's delivered flow (template entry wrapping the legacy menu family) was
revised by developer-direction during P5 (#43): the template menu is now the
app's **single** menu system — the source action set rides it, the slot
select and content screens ride the framework (sub-menus/SceneLoader edges),
`Main`'s fallback and the HUD quit route back to the template menu, the dead
template save machinery is out of the flow, and the legacy wrappers
(`StartMenu`, the legacy Options flow) retire from every active path. The
committed P5 launch probe asserts the revised edges. P5's launch-probe scope
rides these surfaces unchanged (the probe's route pin was aligned in #43).

### P5 — harness completion + parity regression

- **Scope**: port the source scratch-harness pattern (`misc/TestScene.tscn`
  driver) onto the #3 gdUnit surface, asserting the P3 loop-state claims;
  trap-table regression sweep — every row below verified against the shipped
  corpus; template-path launch probe (menu → start → in-game → back to menu);
  parity gates close the conversion.
- **Seams**: consumes all prior points' exit evidence; the parity gates are
  the conversion's closure bar.
- **Exit evidence**: SC-2/SC-3-class instruments green on the assembled game;
  the trap-table sweep report; [BITROT] #23 closable per its promotion path
  (the migration spec'd as parts through P2's ticket).

## Modernization mandate

**No deprecated 4.x surface enters the ported corpus.** The port lands directly
on current classes: `TileMapLayer` (the `TileMap` deprecation banner is the
witnessed encounter — ticketed as [BITROT] #23), `max_contacts_reported`,
current signal signatures, `FontFile`. Deprecated-surface renames ride the
phase that touches them; where 4.8 still ships a deprecated class, the corpus
never uses it. Every phase spec (P1–P5) carries this mandate as a requirement.

## Template ownership map

Ownership split between the maaacks template (delivered in `mukunum-akisuwok-mayuk/`)
and the game's ported surfaces:

| Surface | Template (maaacks) owns | Game owns / adapts | Phase |
|---|---|---|---|
| Entry point | `main_menu` stays `run/main_scene` | game's `Main.tscn` becomes the loaded game scene, not the entry | P1 registration, P4 wiring |
| Autoloads | AppConfig, SceneLoader, ProjectMusicController, ProjectUISoundController | dieTracker, consts, numberAudio, PackedScenes register alongside; declaration order preserved | P1 (registration probe) |
| Scene transitions | SceneLoader flow for menu↔game | FadeOutIn shrinks to in-game transitions behind the loader's edges | P4 |
| Menus | menu framework (main/options/about) | 3.x menu family rebuilt on it or retired for template equivalents; OptionsMenu binds the template's audio sliders | P4 |
| Music | ProjectMusicController | game's per-level track list/cycling; bus relationship per controller | P4 |
| Settings persistence | AppConfig conventions | GameSlot save files (`user://`) file-separated; GameSettingsClass bindings | P3 save logic, P4 bindings |
| Theming | template theme conventions | CherokeeHandone fonts as game `FontFile` ride the template theme; editor-icon theme not ported | P4 |
| Audio buses | template bus-layout respect (`disable_install_audio_busses=true` — repo layout governs) | Master/Music/Fx targets kept game-side | P4 |

Invariants: **P2 and P3 are template-neutral** (the headless driver launches
level scenes directly); P1's registration probe catches template-autoload
ordering interactions early instead of hiding them until P4; **P5 exercises
the template path** (menus are bypassed by the driver, so the launch probe
proves the adapted flow).

## Trap table

Compiles-but-behaves-differently conversion items — the class SC-1-style token
scans never catch. Facts per the research card; each row also names the phase
that owns its fix and its in-loop verification.

| # | 3.x fact | 4.x fact | Fix shape | Phase |
|---|---|---|---|---|
| 1 | `map_to_world` returns the cell's **top-left corner** | `map_to_local` returns the **center** | delete the `+= cell_size/2` offsets on portal placement; `world_to_map`→`local_to_map` | P2 |
| 2 | collision signals report the **TileMap node** (`body is TileMap` in die/enemy checks) | TileMap keeps reporting itself; the TileMapLayer identity is a docs gap | P2's in-engine probe decides the check (`body is TileMapLayer` expected); record before P3 writes any check | P2 |
| 3 | `RectangleShape2D.extents` is **half**-size | `size` is **full**-size | halve computed extents (die collider from texture size) | P3 |
| 4 | `Vector2.angle_to_point` aims with the 3.x direction | flipped — 4.x returns `(b - a).angle()` | verify steering empirically (player `move_to` aim, enemy pathing) | P3 |
| 5 | `apply_impulse(offset, impulse)` | `apply_impulse(impulse, position=ZERO)` — **argument order swapped** | reorder the fireball's 2-arg call; 1-arg calls stay | P3 |
| 6 | `RigidBody2D.MODE_CHARACTER` exists | **removed at 4.0** entirely | design decision: `freeze`/`freeze_mode`/`lock_rotation` or CharacterBody2D — recorded in P3's spec | P3 |
| 7 | collision layer/mask are **TileMap node properties** (level overrides `collision_mask=0`) | they live on **TileSet physics layers**; no node-level collision properties | bake the override's intent into the rebuilt TileSet's physics layer | P2 |
| 8 | project settings: stretch mode `"2d"`, fullscreen bool, pixel-snap keys, `vsync_via_compositor`, GLES2 fallback | `canvas_items` value, `size/mode` enum, `rendering/2d/snap/*` keys; compositor-vsSync and GLES2 keys **dropped**; converter does these **manually** | hand-map the settings in P1; import option keys fixed via the Import dock | P1 |

## Progress (derived from the issue store)

Markers re-derive from the store on every loop transition (`scripts/check_migration_doc.py --sc2` is the zero-divergence checker):

| Point | Marker | Ticket | Derived |
|---|---|---|---|
| P0 | delivered | #24 | 2026-12-03 |
| P1 | delivered | #11 | 2026-12-03 |
| P2 | delivered | #27 | 2026-12-03 |
| P3 | delivered | #30 | 2026-12-03 |
| P4 | delivered | #33 | 2026-12-04 |
| P5 | delivered | #40 | 2026-12-06 |

(Marker derivations cite the merged PRs: P1 #26, P2 #29, P3 #32, P4 #35,
P5 #42; P0's delivery predates that PR-series record — see the store's
#24 record.)

## Updating this roadmap

- **Design half** (target state, workflow contract, phase graph, mandates,
  ownership map, trap table): authored here, **revised in place** at every loop
  transition — a point selected, a point delivered, findings reshaping
  downstream scope, points added/removed/split/merged (splits/merges on the
  developer's selection; a too-fat point splits into two before its ticket
  files).
- **Progress half** (the marker table): derived from the issue store —
  **store first, this document follows** in the same flow that changes ticket
  state, mirroring root `ROADMAP.md`'s contract.
- **Re-derivation check**: `python3 scripts/check_migration_doc.py` re-runs
  after any store-affecting flow that touches this document; its SC-2 mode is
  the derivation checker (zero-divergence contract).
- Per-phase detail files may grow under `docs/migration/` when a phase's
  design needs file-scale depth; this spine links them and never duplicates
  their content.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
