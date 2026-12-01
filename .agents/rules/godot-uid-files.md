<!-- SPDX-FileCopyrightText: 2026 michael-conrad -->
<!-- SPDX-License-Identifier: MIT -->
<!-- Provenance: AI-generated -->
---
name: godot-uid-files
description: Rules for Godot 4.4+ `.uid` sidecar files — commit them, never gitignore
---

# Godot `.uid` Sidecar File Rules

## Context

Since Godot 4.4, GDScript, C#, and shader source files generate a `.uid` sidecar
next to them (e.g. `player.gd` → `player.gd.uid`). The sidecar contains a single
stable identifier like `uid://fkjlqx8er2sg`. Godot stores these UIDs (not paths) in
references — scenes, autoloads, `preload("uid://...")` — so files can be moved outside
the editor without breaking references.

Authoritative sources: [Godot Engine — "UID changes coming to Godot 4.4"](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/),
[Godot docs — Version control systems](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html).

## Mandatory Rules

1. **COMMIT `.uid` files.** They are part of project state, not generated build output.
   Never add `*.uid` to `.gitignore`. Treat them like `package-lock.json`/`Cargo.lock`.
   - If `.uid` files are gitignored, every clone regenerates fresh UIDs, and every
     reference pointing at the original author's UID breaks for collaborators.

2. **Move `.uid` alongside the source file.** When moving a script/shader externally
   (`git mv`), always move its sidecar too:
   ```
   git mv player.gd entities/player/player.gd
   git mv player.gd.uid entities/player/player.gd.uid
   ```
   Never move a source file without its `.uid`.

3. **Keep autoload UID references resolvable.** An autoload registered by UID
   (e.g. `MCPRuntimeProbe="*uid://bsg12huaf1u5i"` in `project.godot`) MUST have its
   `.uid` sidecar committed, or the autoload fails to load on a fresh clone.

4. **Third-party addons.** Commit the `.uid` files that ship inside vendored addons
   (e.g. `addons/godot_mcp/`). The project gitignores only the `.uid` files of
   `gdUnit4/**` as an explicit, documented third-party exception — do not extend that
   exception to other addons without justification.

5. **Deleting a source file.** When deleting a script/shader, deleting its `.uid` is
   optional (not harmful if left), but prefer to remove both to keep the tree clean.

## `.gitignore` Guidance

- `.godot/` (editor cache) — ignore.
- `*.import` / `*.tscn.import` etc. — ignore.
- `*.uid` — **DO NOT ignore.** Commit it.
