# Item 8 — the exhaustive stale-statement sweep (SC-6) — adjudication record
date: 2026-12-11T00:57:42Z UTC; branch: feature/71-godot-4.8-upgrade @ 0b0ff04

sweep: git ls-files (all tracked text; vendored upstream addon content mukunum-akisuwok-mayuk/addons/ and .tools/ excluded; binary media excluded by extension/type), pattern set per SC-6 (4.7+, 4.7-stable, Godot_v4.7-stable, ("4.7", the 4.7.stable check pattern, VERSION_TOKEN = "4.7", bare 4\.7 not part of a 4.7.x/4.7.n version string).

hits adjudicated (final re-run: 19 files):
- stale-statement FAIL -> REMEDIATED THIS SWEEP: docs/AGENTS.md (4 rows: engine-reference 4.8+, directory vendored 4.8-stable, migration ladder 4.8+, working-rule version target 4.8+)
- history/exception (adjudicated, kept): ROADMAP.md (8 — delivered-ticket titles, dated lineage rows); docs/migration/roadmap.md (3 — dated dossier citation rows); docs/godotengine-directory.md L28 (dated citation of the baseline-suite record's title); docs/engine-reference/* (dated per-version fact rows: 4.7-era entries, 4.6→4.7 section headers, 4.7 Changes sections, dated citations — the reference's discipline states history, never current fact); README L34 (dated structure annotation naming the 4.7 area_mask default fact)
- non-statement (adjudicated, kept): Player.tscn/EnemyBase.tscn rotation = 4.71239 (scene numeric value, 3π/4); Main.gd L83 (dated historical annotation in a 3.x-port code comment); all asset SVG hits (vector path coordinates)

the sweep's pre-existing discovery (not a version statement): the P5 marker/store divergence in docs/migration/roadmap.md (P5 'selected' vs store #40 closed) — witnessed failing on trunk state (git stash test at 5e5f860, SC-2 exit 1 before any #71 edit), repaired against delivered ticket truth (PR #42 merged 2026-12-06); check_migration_doc.py exit 0 after the repair.

result: every hit disposed; 0 stale-statement FAIL dispositions remain; both structural instruments exit 0 over the final tree.
