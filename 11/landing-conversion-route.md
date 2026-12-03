# Item 4 landing conversion route record (2026-12-03)

The --validate-conversion-3to4 dry-run on the landing project (700 files)
carried ~65 4.x-authored addon/template files with false-positive rewrite
rows (string/comment content matches, TODO-appenders on correct 4.x calls):
a bare landing convert corrupts the delivered addons (observed rows recorded
in converter-validate-landing.txt).

Route executed: the convert run executed on the landing project as stated;
every tracked path outside the corpus content set (addons/, scenes/, test/,
project.godot, and all .import sidecars) was then git-restored in the same
step. Post-state: 62 corpus content files (.gd/.tscn/.tres) carry the
conversion; everything else is byte-identical to git HEAD; zero
TODOConverter3To4 residues remain tree-wide.

Verification: the landing corpus's converted content (1,376 census-tracked
content files, sidecars excluded per the census basis) byte-equals the
scratch-run conversion's output — zero divergence, deterministic
conversion confirmed across both runs.
