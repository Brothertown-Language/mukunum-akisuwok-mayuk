# Godot Physics — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11 — no 4.8 delta items named for this surface (the stated facts are 4.8-stable currency; the sweep's check instrument confirms)

## What Changed Since ~4.3 (Agent Cutoff)

### 4.7 Changes (Jolt corrections + API adds)
- **`WorldBoundaryShape3D` `plane.d` sign** now follows Godot's Plane
  convention — opposite of 4.6 Jolt (GH-118948); flip signs when porting
- **`SoftBody3D`**: default mass 0 → 1 kg whole-body; `linear_stiffness`
  applies differently for Godot-Physics parity — **re-tune stiffness and
  damping** (GH-116041)
- **`Area3D` now reports `SoftBody3D` overlaps** — layer/mask exclusion as
  needed (GH-114198)
- **Directed one-way collisions**: `CollisionShape2D.one_way_collision_direction`
  (shape-local, any angle) + `PhysicsServer2D.body_set_shape_as_one_way_collision`
  optional `direction` (GH-104736); custom `PhysicsServer2DExtension` overrides
  must take the parameter
- 3D interpolation lives on SceneTree since 4.5 (API unchanged)

### 4.6 Changes
- **Jolt is the default 3D physics engine for NEW projects** (existing keep
  their setting); some HingeJoint3D properties only work with GodotPhysics;
  2D still Godot Physics 2D

### 4.3–4.5 Changes (in training data — verify)
- `RigidBody2D.body_entered` reports the other body — `TileMap` can report
  itself; check `body is TileMap or body is TileMapLayer` (per the 4.7-stable
  class doc; TileMapLayer identity is engine-verify)

## Current API Patterns

### Physics Engine Selection (4.6+)
```gdscript
# Project Settings → Physics → 3D → Physics Engine: Jolt (new-project default)
# vs GodotPhysics3D. 2D: Godot Physics 2D only.
```

### Basic Physics Setup (unchanged core)
```gdscript
# RigidBody3D + CollisionShape3D; continuous CD (.continuous_cd), sleep
# thresholds, .lock_rotation as needed. Gravity: Project Settings →
# Physics → 3D → Default Gravity.
# Area3D for triggers; body_entered/body_exited pairs.
```

### Raycasting (unchanged core)
```gdscript
var query := PhysicsRayQueryParameters3D.create(from, to, mask, [self])
var hit := get_world_3d().direct_space_state.intersect_ray(query)
if hit: react(hit.collider, hit.position, hit.normal)
```

### One-Way Collisions (4.7 — directed)
```gdscript
# CollisionShape2D.one_way_collision = true; .one_way_collision_direction
# sets the pass-through direction (shape-local, any angle) — replaces the
# shape-rotation workaround.
```

## Common Mistakes
- Requiring 3.x-era plane signs for `WorldBoundaryShape3D` under Jolt (4.7
  convention flipped)
- Shipping SoftBody3D content tuned under 4.6 without re-tuning
  `linear_stiffness`/`damping_coefficient` (4.7 rework, GH-116041)
- Assuming old HingeJoint3D behaviors transfer to Jolt unconditionally
  (some properties are GodotPhysics-only)
- Comparing `RigidBody2D` collider to `TileMap` only — `TileMapLayer`
  coexists; check both
- Expecting Jolt on 2D — 2D physics remains Godot Physics 2D

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
