# Tile-id mapping — the painter's vocabulary onto the delivered 4.x TileSet (#27 item 5, SC-2)

Derived exhaustively from the delivered TileSet's recorded rows
(`mukunum-akisuwok-mayuk/levels/Tiles1.tscn`, the P1-resaved 4.x form) against
the paint flow (`levels/LevelMap.gd`) and the 3.x sibling's painting semantics
(`~/git/NumbersMaze.godot/levels/LevelMap.gd`, read-only reference).

## Derivation

- The 3.x `Tiles1.tscn` TileSet carried tile ids `0..23` (`tiles-3.png N`,
  `tile_mode = 0` — single, non-autotile): the painter's `set_cell(x, y, id)`
  passed the tile id directly. The P1 re-save preserved the same 24 tiles as
  4.x `TileSetAtlasSource` sub-resources keyed `sources/0..23`, each on the
  shared `tiles-3.png` texture, each with its base tile at atlas coords
  `(0, 0)` and the 3.x alternative/flipped variants preserved as
  `0:0/N` alternative tiles (N = 0..7) off that same base.
- The painting flow uses exactly 24 ids: the wall-bitmask ids `0..15`
  (`ix` = N|1·W-north, 2·east, 4·south, 8·west over the MazeGenerator wall
  record) and the border ids `16..19` (top/right/bottom/left) and corner ids
  `20..23` (`(w,·)`/`(-1,·)`/`(·,h)`/`(·,-1)` coordinates) — the border/corner
  mapping is positional, identical in both the 3.x and migrated flows.
- The delivered TileSet's source set covers the painter's inventory
  exhaustively: 24 sources ↔ 24 ids, bijective. A painter id maps to the
  source of the same key with the base alternative (alternative tile `0`) —
  the 3.x plain `set_cell(id)` form carried no alternative token, so the
  alternate flip variants are *not* painted by the flow (they exist as
  unpainted vocabulary; the parity driver's painted inventory pins this).
- The `set_cell` call site on `TileMapLayer` therefore carries
  `(coords, source_id=id, atlas_coords=(0,0), alternative_tile=0)`.

## The table

```tsv
0	source_id=0	atlas_coords=(0,0)	alternative_tile=0
1	source_id=1	atlas_coords=(0,0)	alternative_tile=0
2	source_id=2	atlas_coords=(0,0)	alternative_tile=0
3	source_id=3	atlas_coords=(0,0)	alternative_tile=0
4	source_id=4	atlas_coords=(0,0)	alternative_tile=0
5	source_id=5	atlas_coords=(0,0)	alternative_tile=0
6	source_id=6	atlas_coords=(0,0)	alternative_tile=0
7	source_id=7	atlas_coords=(0,0)	alternative_tile=0
8	source_id=8	atlas_coords=(0,0)	alternative_tile=0
9	source_id=9	atlas_coords=(0,0)	alternative_tile=0
10	source_id=10	atlas_coords=(0,0)	alternative_tile=0
11	source_id=11	atlas_coords=(0,0)	alternative_tile=0
12	source_id=12	atlas_coords=(0,0)	alternative_tile=0
13	source_id=13	atlas_coords=(0,0)	alternative_tile=0
14	source_id=14	atlas_coords=(0,0)	alternative_tile=0
15	source_id=15	atlas_coords=(0,0)	alternative_tile=0
16	source_id=16	atlas_coords=(0,0)	alternative_tile=0
17	source_id=17	atlas_coords=(0,0)	alternative_tile=0
18	source_id=18	atlas_coords=(0,0)	alternative_tile=0
19	source_id=19	atlas_coords=(0,0)	alternative_tile=0
20	source_id=20	atlas_coords=(0,0)	alternative_tile=0
21	source_id=21	atlas_coords=(0,0)	alternative_tile=0
22	source_id=22	atlas_coords=(0,0)	alternative_tile=0
23	source_id=23	atlas_coords=(0,0)	alternative_tile=0
```

Coverage: ids 0–23 = the painter's full inventory (wall bitmask 0–15, borders
16–19, corners 20–23) — every id the painting flow uses, mapped; no id left
implicit.

## Instrumentation

The migration scan (`check_p1_spine.py --migration-scan`) reads this table for
its `mapping-evidence` (existence + 24-id coverage) and `code-mapping-match`
(the code-side lookup's entries equal these rows) classes; the item-9 code-side
lookup in `LevelMap.gd` carries entries identical to the rows above; the
item-10 parity driver asserts the painted inventory against this mapping.

## P3-facing read (R-7)

The vocabulary a gameplay phase consumes: painted ids resolve through
`LevelMap.gd`'s code-side lookup (this table, item 9); the collision-body
identity answer lives in `collision-body-identity.md` (item 4).
