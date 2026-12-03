# [BITROT] Godot TileMap class deprecated in engine 4.x — port corpus must ride TileMapLayer

Light ticket per the Deprecation Encounter Protocol (R-4/R-5/R-13, deck guideline
`.opencode/guidelines/deprecation-encounter-protocol.md`). This is a spec-format
initial artifact pending developer triage; no plan, no scope expansion proposed.

- Filed: 2026-12-03 (UTC), encounter researched and live-verified 2026-12-02.
- Remote tracker: https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/23
- Encounter's research card: `.issues/research-cards/godot-3to4-migration-20261202.yaml`
- Labels: `bitrot` only (no `needs-approval` — light ticket, not a spec awaiting approval).

## Problem

Godot Engine's `TileMap` class carries an engine-side deprecation banner on the
current stable docs line (docs.godotengine.org/en/stable renders
"Godot Engine 4.7 documentation"):

> "Deprecated: Use multiple TileMapLayer nodes instead. To convert a TileMap to
> a set of TileMapLayer nodes, open the TileMap bottom panel with the node
> selected, click the toolbox icon in the top-right corner and choose 'Extract
> TileMap layers as individual TileMapLayer nodes'."

Witnessed evidence (live sources, verified 2026-12-02):

- Deprecated surface: `TileMap` class —
  https://docs.godotengine.org/en/stable/classes/class_tilemap.html
- Replacement surface: `TileMapLayer` node, available since Godot 4.3 and the
  recommended node —
  https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html
- Removal status: `TileMap` is **not removed** in any shipped 4.x up to
  4.7.2-stable (the class is still present in the 4.7.2 tree; the class is
  being moved to a module per godotengine/godot#121548). Deprecation ≠ removal:
  this is a forward-looking corpus constraint, not a breakage report.

## Scope

- **This repository: not-in-use (R-5).** The Godot 4.7 baseline project at
  `mukunum-akisuwok-mayuk/` currently has zero TileMap usage. Ticketed anyway
  per R-5: usage may exist in sibling projects and is unknowable from one
  repository's perspective.
- **The usage lives in the port input.** The read-only sibling source repo
  `NumbersMaze.godot` (Godot 3.x, never edited from this repo) uses:
  - TileMap **nodes**: `levels/Tiles1.tscn`, `levels/LevelMap.tscn`
  - TileMap **API in GDScript**: `levels/LevelMap.gd` — `set_cell`,
    `map_to_world`, `cell_size`; `scripts/maze/PathFinder.gd` — `world_to_map`
- **The port that would carry the deprecated surface is governed by open spec
  #11** ([SPEC] Cherokee Numbers Maze — Godot 3.x→4.7+ code port), whose
  in-progress roadmap discussion (2026-12-02) mandates migrating to
  TileMapLayer — the deprecated surface is planned to never enter this repo's
  corpus.

## Proximity / mechanical-ness

The `TileMap` → `TileMapLayer` migration is **not mechanical**:

- Structural node migration: `TileMap` → `TileMapLayer` (one node per layer),
  plus TileSet resource restructure.
- API renames change semantics, not just names: `map_to_world` → `map_to_local`
  carries a center-vs-corner semantics change (world→local cell mapping); a
  mechanical find-and-replace would be wrong.

It is planned as an explicit phase of the #11 phased port (spec under revision
in discussion as of 2026-12-02, not yet filed as parts).

## Impact

- **Port corpus:** the #11 phased port must ride `TileMapLayer` from the start;
  no TileMap-based nodes or TileMap-API scripts (scene or GDScript) enter
  `mukunum-akisuwok-mayuk/`.
- **Risk:** low at present (zero in-repo usage); rises when the #11 port begins
  importing scene and GDScript content from `NumbersMaze.godot`.
- **No in-passing swap applies (R-2):** this repo has no code currently being
  rewritten against the deprecated surface; R-1 is honored prospectively by
  keeping the deprecated surface out of the corpus.

## Promotion path (stated per R-13)

Developer triage → the #11 phased port specs carry the TileMapLayer migration
as their own phase; this ticket stays open until the migration is spec'd as
parts (sub-issue linkage to #11 parts may be added at that time). This ticket
proposes no scope beyond triage: it records the encounter and the constraint.

## Filing trace

- Search-before-POST (2026-12-03, this filing): local store `.issues/` swept —
  13 records (1, 2, 3, 4, 5, 6, 8, 9, 11, 12, 14, 15, 18), all `[SPEC]`-titled,
  zero `[BITROT]` records; remote tracker swept
  (`gh issue list --state all --search "[BITROT]"` and full listing, plus
  `gh label list --search bitrot`) — zero `[BITROT]` issues, no `bitrot` label.
  No existing ticket on this deprecation → filed new per R-4.
- `bitrot` label created at first filing
  (`gh label create bitrot --description "Witnessed deprecated-surface
  encounter — light ticket pending developer triage" --color F9A825`).
- Remote-first filing honored (number #23 assigned by `gh issue create`),
  local mirror registered at the remote-assigned number, `.counter` advanced
  to max(18, 23) = 23 as post-filing maintenance (issues card §2).
