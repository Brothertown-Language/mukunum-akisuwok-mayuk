# Godot Navigation — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11 — no 4.8 delta items named for this surface (the stated facts are 4.8-stable currency; the sweep's check instrument confirms)

## What Changed Since ~4.3 (Agent Cutoff)

### 4.7 Changes
- Fix-level only (SplineIK-adjacent navigation crash fixes, GH-119022 /
  GH-118867) — no navigation breaking entries in the 4.6→4.7 migration guide

### 4.5 Changes
- **Dedicated 2D navigation server**: `NavigationServer2D` is no longer a
  proxy of the 3D server — independently tweakable, and 2D-only exports
  shrink (GH-101504)
- `NavigationServer2D/3D.query_path` gained an optional `callback` parameter
  (4.4, GH-100129)

### 4.3 Changes (in training data — verify)
- TileMapLayer-era navigation on the dedicated 2D server path
- 4.0-era: `NavigationRegion2D` dropped `avoidance_layers`,
  `constrain_avoidance`

## Current API Patterns

### NavigationAgent3D (preferred for most cases)
```gdscript
# NavigationAgent3D child of the moving node: .target_position = goal;
# await its pathfinding or use .get_next_path_position() every physics tick.
# Set .path_desired_distance / .target_desired_distance to tune arrival.
```

### NavigationAgent2D
```gdscript
# Same contract as 3D against NavigationServer2D (dedicated since 4.5);
# region meshes from NavigationPolygon; velocity smoothing via
# NavigationAgent2D.velocity + .set_velocity() avoidance callbacks.
```

### Low-Level Path Query (3D)
```gdscript
# NavigationServer3D.map_get_path(map_rid, from, to, optimize, navigation_layers)
# RID-scoped: get via .get_navigation_map() on the region/agent.
```

### Avoidance
```gdscript
# RVO agents configured on NavigationAgent2D/3D (.avoidance_enabled,
# radius, height, priority); write velocity via set_velocity() from
# safe_velocity in _physics_process.
```

### Navigation Layers
```gdscript
# Layers filter which regions/agents interact; .navigation_layers bitmask
# on agents + regions; server queries accept a layers mask.
```

## Common Mistakes
- Waiting for the 2D server to "sync from 3D" — since 4.5 it is dedicated;
  2D and 3D tuning are independent
- Moving nodes by `get_next_path_position()` without a physics frame gate —
  call it in `_physics_process`, not every idle frame
- Setting `target_position` every frame on an agent mid-path recalculation —
  gate updates on path invalidation/arrival
- Assuming world coordinates for map RIDs — RIDs come from the region/agent
  nodes you placed, not a global map id

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
