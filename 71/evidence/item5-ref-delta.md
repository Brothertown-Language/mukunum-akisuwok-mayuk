date: 2026-12-11T00:52:22Z UTC; branch: feature/71-godot-4.8-upgrade @ c3811c0

Item 5 executed instruments (SC-8 per-item greps over the sub-deliverables):
1. lineage row: grep '^\| 4\.8 \| 2026-12-10' docs/engine-reference/VERSION.md -> 1 hit (timeline row, MEDIUM for this repo)
2. header-block current-stable: 'Documented version: Godot 4.8+ (pinned binary 4.8-stable; current upstream stable release 4.8-stable)' VERSION.md:3-4
3. Point releases line: VERSION.md:38 '4.7.1 (2026-07-14) and 4.7.2 (2026-08-18) are the delivered 4.7 lineage this environment upgraded from; no 'current' attachment to 4.7.x'
4. knowledge-gap window: VERSION.md:16 section names 4.4 through 4.8
5. breaking-changes.md '4.7 -> 4.8 (December 2026)' section: migration-guide URL + dated verification (2026-12-10) + changelog URL; 9 delta rows
6. deprecated-apis.md 4.8 rows: _get_stream_name (GH-120242), SpinBox prefix/suffix (GH-103998), get_editor_main_screen (GH-113051), OS.RenderingDriver (GH-121465), String.format nested-Array (GH-86929); header carries the 4.8 migration-guide URL + verified-live date
7. mapped topic docs (research-card mapping, implementation-refined): audio.md (4.8 data-accessor rework/generates Limiter/PulseAudio rows), ui.md (SpinBox deprecation + theme sound/additive rows + stated-absence theme note), animation.md (triangles removed + BoneSpaceAdjuster3D), rendering.md (depth-buffer resolve flag + new-project-only note), input.md (new-project-only note + orientation_changed/SensorOrientation + ui_toggle_fullscreen) — each carries 'Engine: Godot 4.8+ | Last verified: 2026-12-11'
8. check_engine_reference.py over the post-Item-5 tree: exit 0 (with token still 4.7), per-check PASS lines in session output
