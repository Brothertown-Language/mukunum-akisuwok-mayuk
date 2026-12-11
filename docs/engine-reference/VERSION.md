# Godot Engine — Version Reference

**Documented version: Godot 4.8+** (pinned binary **4.8-stable**; current
upstream stable release **4.8-stable**).

Last verified: 2026-12-11

| Field | Value |
|-------|-------|
| **Engine Version** | Godot 4.8+ |
| **Binary pin (this repo)** | `4.8-stable` — `official.6b1d9928d` (tri-point record in `docs/godotengine-directory.md`) |
| **Project Pinned** | 2026-12-01 (engine provisioning, issue #8; delivered via PR #10) — bumped to **4.8-stable** 2026-12-10 (issue #71) |
| **Last Verified** | 2026-12-11 |
| **Agent Training Data** | varies by model; GLM-5.3-Flash (this repo's working agent) covers Godot up to ~4.3 — **never trust training data without live verification** |

## Knowledge Gap Warning

Agent training data on Godot effectively ends around **4.3**. Versions 4.4,
4.5, 4.6, 4.7, and 4.8 introduced significant changes models do not reliably
know: Jolt physics, the new accessibility API, input device-ID changes, HDR
output, a series of default-value and return-type changes, and the 4.8
GDScript rename/behavior delta (all documented in this directory — the 4.8
items in `breaking-changes.md` and `deprecated-apis.md`, verified against the
live 4.8 sources 2026-12-10). Always cross-reference this directory — then
the official docs — before suggesting Godot API calls.

## Post-Cutoff Version Timeline

| Version | Released | Risk | Key Theme |
|---------|----------|------|-----------|
| 4.4 | 2025-03 | MEDIUM | FileAccess `store_*` return types, shader texture-parameter types (`Texture2D`→`Texture`), `RenderingDevice.draw_list_begin` param cull, `@export_file` `uid://` paths |
| 4.5 | 2025-09 | HIGH | GDScript variadic args + `@abstract`, Shader Baker/SMAA, dedicated 2D navigation server, `duplicate_deep()`, AccessKit screen-reader support, FoldableContainer, SDL3 gamepad driver, Android 16KB pages |
| 4.6 | 2026-01 | HIGH | Jolt default 3D engine, D3D12 default on Windows, glow-before-tonemap, IK restored via `SkeletonModifier3D`, dual-focus UI, AgX tonemapper, editor Modern theme |
| 4.7 | 2026-06-18 | HIGH | AccessibilityServer singleton, input device-ID constants, HDR output, RichTextLabel `ImageUnit` image sizing, directed one-way collisions, AudioStreamPlayer `area_mask` default change, XR moves to Mobile renderer recommendation |
| 4.8 | 2026-12-10 | MEDIUM (for this repo) | GDScript rename delta (`Image.compress` `astc_format`→`profile`; `Array` method-param renames), audio-stream data accessors reworked, editor main screens become docks (`EditorInterface.get_editor_main_screen` deprecated), text-resource serialization churn, editor-plugin docks (GH-92102/113051/118870/115003/121426) |

Point releases: 4.7.1 (2026-07-14) and 4.7.2 (2026-08-18) are the delivered
4.7 lineage this environment upgraded from; 4.8-stable is the current stable
release (no 4.8 point releases as of 2026-12-10).

## Verified Sources

- Official docs: https://docs.godotengine.org/en/stable/
- 4.6→4.7 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html
- 4.7→4.8 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html
- 4.4→4.5 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.5.html
- 4.3→4.4 migration: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.4.html
- Changelog: https://github.com/godotengine/godot/blob/master/CHANGELOG.md
- Release notes: https://godotengine.org/releases/4.8/ (4.7: https://godotengine.org/releases/4.7/ ; 4.5: https://godotengine.org/releases/4.5/ ; 4.6: https://godotengine.org/releases/4.6/)
- Release tags: https://github.com/godotengine/godot/releases/tag/4.8-stable (also `4.7-stable`, `4.7.1-stable`, `4.7.2-stable`)

A version bump in the environment (issue #8 upgrate route) triggers a sweep
of every topic file's version statement — the reference's edge-case rule
(spec KDD-2). Between sweeps, staleness is a disclosed trade-off, never
pretended currency.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
