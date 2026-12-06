# Godot Engine — Version Reference

**Documented version: Godot 4.7+** (pinned binary **4.7-stable**; current
upstream stable release **4.7.2**).

Last verified: 2026-12-05

| Field | Value |
|-------|-------|
| **Engine Version** | Godot 4.7+ |
| **Binary pin (this repo)** | `4.7-stable` — `official.5b4e0cb` (tri-point record in `docs/godotengine-directory.md`) |
| **Project Pinned** | 2026-12-01 (engine provisioning, issue #8; delivered via PR #10) |
| **Last Verified** | 2026-12-05 |
| **Agent Training Data** | varies by model; GLM-5.3-Flash (this repo's working agent) covers Godot up to ~4.3 — **never trust training data without live verification** |

## Knowledge Gap Warning

Agent training data on Godot effectively ends around **4.3**. Versions 4.4,
4.5, 4.6, and 4.7 introduced significant changes models do not reliably know:
Jolt physics, the new accessibility API, input device-ID changes, HDR output,
and a series of default-value and return-type changes (all documented in this
directory). Always cross-reference this directory — then the official docs —
before suggesting Godot API calls.

## Post-Cutoff Version Timeline

| Version | Released | Risk | Key Theme |
|---------|----------|------|-----------|
| 4.4 | 2025-03 | MEDIUM | FileAccess `store_*` return types, shader texture-parameter types (`Texture2D`→`Texture`), `RenderingDevice.draw_list_begin` param cull, `@export_file` `uid://` paths |
| 4.5 | 2025-09 | HIGH | GDScript variadic args + `@abstract`, Shader Baker/SMAA, dedicated 2D navigation server, `duplicate_deep()`, AccessKit screen-reader support, FoldableContainer, SDL3 gamepad driver, Android 16KB pages |
| 4.6 | 2026-01 | HIGH | Jolt default 3D engine, D3D12 default on Windows, glow-before-tonemap, IK restored via `SkeletonModifier3D`, dual-focus UI, AgX tonemapper, editor Modern theme |
| 4.7 | 2026-06-18 | HIGH | AccessibilityServer singleton, input device-ID constants, HDR output, RichTextLabel `ImageUnit` image sizing, directed one-way collisions, AudioStreamPlayer `area_mask` default change, XR moves to Mobile renderer recommendation |

Point releases: 4.7.1 (2026-07-14), 4.7.2 (2026-08-18, current).

## Verified Sources

- Official docs: https://docs.godotengine.org/en/stable/
- 4.6→4.7 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html
- 4.4→4.5 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.5.html
- 4.3→4.4 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.4.html
- Changelog: https://github.com/godotengine/godot/blob/master/CHANGELOG.md
- Release notes: https://godotengine.org/releases/4.7/ (4.5: https://godotengine.org/releases/4.5/ ; 4.6: https://godotengine.org/releases/4.6/)
- Release tags: https://github.com/godotengine/godot/releases/tag/4.7-stable (also `4.7.1-stable`, `4.7.2-stable`)

A version bump in the environment (issue #8 upgrate route) triggers a sweep
of every topic file's version statement — the reference's edge-case rule
(spec KDD-2). Between sweeps, staleness is a disclosed trade-off, never
pretended currency.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
