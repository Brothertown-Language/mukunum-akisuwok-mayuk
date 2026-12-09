# SC-2 gate log — the #52 whole-tree gates (2026-12-09, post-deletion tree @ aa0214e)

## (1a) reference sweep, RAW form over the R-2 file set (*.gd|*.tscn|*.tres|*.py + project.godot; game-content trees + the flow-consumed addon content + project.godot + repo-root scripts/*.py):
scripts/check_p4_presentation.py:6:SC-4 gate (--sc4): menu/HUD surfaces carry no menu-theme.tres ext_resource
scripts/check_p4_presentation.py:60:        if "menu-theme.tres" in text:
scripts/check_p4_presentation.py:61:            fails.append(f"FAIL sc4: {rel} still references the editor-icon menu-theme.tres")

  Raw form: 3 rows, every one the checker's own assert-zero needle set (guard content retained per R-2's checker scoping — its registered scan rows are #51's sweep object).

## (1b) the checker-scoped form (checker script excluded) — zero rows across all three legs:
  leg game-trees+addon: 0 rows
  leg project.godot: 0 rows
  leg repo-root scripts/*.py (checker excluded): 0 rows

## (2a) the per-node-override classes over game-owned *.tscn (the eleven game-content trees + project.godot; vendored addon excluded per the KDD):
  zero theme_override_fonts rows
  zero theme_override_colors/font_outline_color rows
  zero theme_override_constants/outline_size rows
  (grep exit 1 = no rows)

## (2b) the theme_override_font_sizes carrier class — exactly one row:
mukunum-akisuwok-mayuk/scenes/menus/main_menu/main_menu.tscn:61:theme_override_font_sizes/font_size = 128
  row site: scenes/menus/main_menu/main_menu.tscn — the entry TitleLabel node (node opens at tscn row 56; theme_type_variation = &"Title" at row 60, the size carrier at row 61), #50's R-2 designed exception; no secondary carrier row (the class's full sweep above is the single row).

## (3) themes/ holds exactly:
game_theme.tres

## (4) the checker's executed gate run (registered scan rows over the live trees, post-deletion, unchanged):
OK: selected P4 structural gates pass
