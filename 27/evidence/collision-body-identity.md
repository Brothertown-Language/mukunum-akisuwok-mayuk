# Collision-body identity — the probe's recorded answer (#27 item 4, SC-6)

The docs-gap answer the migration research card records (`godot-3to4-migration-20261202.yaml`,
the body-identity row): what node the engine's collision reporting surface
carries for `TileMapLayer` cells. Measured in-engine against the vendored
4.7-stable binary on 2026-12-03.

## Answer

**`TileMapLayer`** — the physics contact reports the `TileMapLayer` node itself
`body_entered` carries the TileMapLayer node as the reported body; the layer's
cell physics chunks are internal to the layer node (the 4.5+ chunked internal
shapes report through the layer's identity, not visible chunk nodes).

## Scenario (the probe suite's measured case)

`test/CollisionBodyProbeTest.gd::test_collision_body_identity_probe` (smoke tier):

1. `res://levels/Tiles1.tscn` instantiated — the migrated root node is a
   `TileMapLayer` (asserted), added to the tree.
2. A wall cell painted directly: `set_cell(Vector2i(0,0), 6, Vector2i(0,0), 0)`
   — source 6 is a delivered atlas source whose TileData carries physics
   polygons; `get_cell_tile_data` non-null asserted.
3. A `RigidBody2D` (`contact_monitor = true`, circle r=16) dropped from
   `(64, -200)` onto the wall cell center `(64, 64)`; up to 240 physics frames
   for the contact (measured contact step ≈ 1.8 s).
4. The `body_entered` signal's node captured: reported `get_class()` =
   **`TileMapLayer`**.

The suite asserts the live answer equals this recorded answer (its
`EXPECTED_ANSWER` constant) — the recorded-one assertion, per the evidence
record the scan instrument (`check_p1_spine.py --migration-scan`) re-checks
against the corpus's body-check sites.

## Consumption

- The corpus's two `body is` sites (`nodes/DieNode.gd`, `enemies/EnemySparklingFireball.gd`)
  re-point onto `body is TileMapLayer` (this recording, R-5).
- P3's gameplay `body is` checks read this record — the answer is recorded
  before P3 writes any body-is check (the trap-table row-2 order).
