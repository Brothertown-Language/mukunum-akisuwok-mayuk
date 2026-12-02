# [PLAN] #4 — Godot 4.7+ project baseline — mukunum-akisuwok-mayuk/ skeleton + maaacks template scaffold

## Goal

Stand up the `mukunum-akisuwok-mayuk/` Godot 4.7+ project skeleton (layout mirroring the reviewed sibling `catacomb-paws/my-game/`) with `maaacks_game_template` vendored as the menu/autoload scaffold — zero game code, verified by three probes plus a wiring grep set.

## Execution surface

- Repo: `mukunum-akisuwok-mayuk` (workspace root; no registered submodules — `git submodule status` empty).
- Files: `mukunum-akisuwok-mayuk/` (new tree): `project.godot`, `addons/maaacks_game_template/` (vendored copy), `scenes/` (main menu scene), `.gitignore` inside the project (Godot conventions per sibling).
- Vendor source (read-only reference): `/home/muksihs/git/catacomb-paws/my-game/addons/maaacks_game_template/` — reviewed 2026-11-30; its files are inputs, never edits (same posture as the spec's `NumbersMaze.godot` rule).
- Build framework: none declared — verification runs the deliverables' own instruments (headless binary probes + grep); nothing else builds here.

## Verified facts stated once (input to items)

- Vendored binary present at `.godotengine/Godot_v4.7-stable_linux.x86_64`, version `4.7.stable.official.5b4e0cb0f` (#8 delivered, merged PR #10).
- Sibling wiring reviewed live 2026-12-02: `project.godot` — `config_version=5`, `config/features=PackedStringArray("4.7")`, main scene, autoload block with `AppConfig`/`SceneLoader`/`ProjectMusicController`/`ProjectUISoundController` entries pointed at `addons/maaacks_game_template/base/nodes/autoloads/…`, `editor_plugins/enabled` carrying `addons/maaacks_game_template/plugin.cfg`, and the `[maaacks_game_template]` wizard-state keys (`disable_install_wizard=true`, `disable_install_audio_busses=true`).
- Template menu scene reference: `addons/maaacks_game_template/examples/scenes/menus/main_menu/main_menu.tscn`.
- **Implementation amendment (2026-12-02, blocker re-evaluation):** live diff against upstream stock `Maaack/Godot-Game-Template` v1.4.8 (fetched 2026-12-02) showed the sibling's vendored copy carries integration deltas from the sibling's own couch-party commit (`0d7d7f6`): a `PartySession`-dependent `scene_loader.gd` overlay, an `autoload_registration_result.md` install-wizard artifact, and compiled `.translation` files replacing stock CSVs. The `PartySession` dependency left the launch probe with parse errors — unsatisfiable SC-3. Resolution: Item 1's vendor source is **upstream stock v1.4.8** (identical to the reviewed copy minus the out-of-scope integration residue); the reviewed sibling reference remains the wiring/menu-scene source (Item 2).
- Game-specific sibling surface (PartySession autoload, gdUnit4, godot_mcp plugins, game scenes/scripts) is out of scope here — #9/#11/#3 territory; excluded.

## Dependency order

Items 1 → 2 → 3 (3 is verification-only, runs last).

## Items

### Item 1 — vendor the template addon (SC-2 content half) — tier: regression; instrument class: structural + runtime behavioral

- Deliverable: `mukunum-akisuwok-mayuk/addons/maaacks_game_template/` — full vendored copy of the reviewed sibling's addon dir (base + examples + installer + docs, as-is).
- RED: directory absent — structural check fails.
- GREEN: copy (read-only source; this repo receives the copy). No content edits — the template is vendored as-is per spec DD-3.
- Instrument: directory tree exists; `plugin.cfg` present.

### Item 2 — project skeleton: project.godot + main menu scene (SC-1, SC-2 wiring half, SC-4) — tier: regression; instrument class: structural + runtime behavioral

- Deliverable: `mukunum-akisuwok-mayuk/project.godot` (modeled on the sibling's wiring, template-only: `config_version=5`, features `("4.7")`, `editor_plugins/enabled` maaacks only, the four template autoload entries, `[maaacks_game_template]` wizard-state keys per DD-2, `application/run/main_scene` wired) + `mukunum-akisuwok-mayuk/scenes/menus/main_menu/main_menu.tscn` (in-project main menu, adapted from the template's examples main menu per the sibling's in-project scene pattern) + project-local `.gitignore` (`.godot/` per Godot convention).
- RED: greps on absent file fail (SC-1 features line, SC-2 autoload block, SC-4 main_scene).
- GREEN: write the file and scene.
- Instrument: SC-2 grep set (autoload block carries the four entries; `editor_plugins/enabled` carries `addons/maaacks_game_template/plugin.cfg`); SC-4 grep + scene existence.

### Item 3 — behavioral probes (SC-1 behavioral half, SC-3) — verification-only

- SC-1: headless import with the vendored binary in `mukunum-akisuwok-mayuk/` → exit 0.
- SC-3: headless launch probe of the main menu scene path → loads without load errors.
- No GREEN; instruments run at suite-green against the final committed tree.

## Traceability

| Item | SC | Requirement |
|---|---|---|
| 1 | SC-2 (content) | R-2 |
| 2 | SC-1 (declarative), SC-2 (wiring), SC-4 | R-1, R-2 |
| 3 | SC-1 (behavioral), SC-3 | R-1, R-2 |
