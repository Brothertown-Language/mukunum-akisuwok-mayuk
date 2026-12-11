# Godot Animation — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11

## What Changed Since ~4.3 (Agent Cutoff)

### 4.8 Changes
- **`AnimationNodeBlendSpace2D` property `triangles` removed** (GH-121318)
  — code reading/writing the triangles property reworks to the blend-space
  editing API
- **`BoneSpreader3D` renamed `BoneSpaceAdjuster3D`** (GH-122888)

### 4.7 Changes
- **`Animation.length`** metadata float → double (C# recompile required, GH-116394)
- **Blend-space points are nameable** — `add_blend_point(..., name)` (GH-110369)
- **`LookAtModifier3D.relative`** now defaults to `false` (was `true`)
- **Ping-pong playback** for SpriteFrames/AnimatedSprite2D/3D
- IK chain actively iterated: SplineIK crash fixes, SkeletonModifier3D
  node-path validation

### 4.6 Changes
- **IK fully restored** via `SkeletonModifier3D` nodes
- **AnimationMixer consolidation** (4.3→ present): `callback_mode_method`,
  `active` live on the base class

### 4.3–4.5 Changes (in/near training data — verify)
- **`BoneConstraint3D`** (4.5): AimModifier3D, CopyTransformModifier3D,
  ConvertTransformModifier3D
- **`skeleton_updated` signal** (4.3): replaces `bone_pose_updated`
- **`add_bone` returns int32** (4.3)

## Current API Patterns

### IK Setup (4.6+ — the modern chain)
```gdscript
# Solvers are SkeletonModifier3D child nodes on the Skeleton3D:
# TwoBoneIK3D, SplineIK3D, FABRIK3D, CCDIK3D, JacobianIK3D (+ constraints).
# Add the modifier under the Skeleton3D, point its target, keep it enabled.
# LookAt: LookAtModifier3D — .relative now defaults to false (4.7).
```

### AnimationPlayer / AnimationTree (mixed-in base)
```gdscript
# Callback/method handling and .active moved to AnimationMixer (4.3).
# Signal: skeleton_updated (not bone_pose_updated).
```

### Blend Spaces (4.7)
```gdscript
# AnimationNodeBlendSpace1D/2D.add_blend_point(node, pos, index, name)
# Points can carry names for editor/runtime addressing.
```

## Common Mistakes
- Reaching for the old 3.x IK (`SkeletonIK3D`) — it is gone; build on
  SkeletonModifier3D children
- Assuming `LookAtModifier3D` follows relative targets (4.7 default flipped)
- Writing an override of a typed-return animation method without an explicit
  `return` (4.7 hard requirement, GH-115763)
- Referencing `bone_pose_updated` — renamed `skeleton_updated` in 4.3
- Calling `AnimationPlayer.playback_active` — use `AnimationMixer.active`

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
