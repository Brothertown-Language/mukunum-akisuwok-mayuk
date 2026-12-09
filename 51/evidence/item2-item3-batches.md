# #51 items 2+3 — the variation rows batch + the live read-back probe

## Item 2 (the rows batch — gdmcp execute_editor_script, success:true)

removed: { "ext_wrappers": 4, "outline_color": 3, "outline_size": 3, "font": 9, "font_size": 9, "ink_color": 5 }
variation rows inserted: 9 (TL, Score, Challenge, Paused, Instructions_1..5)

Post-batch verify (12 rows, success:true): CherokeeHandone rows 0 (node+ext alike); SoundFx/title-bar/PNG retained; paused stylebox 1; separators 3; HudHeader 2 / HudScore 1 / HudOverlay 1 / Body 5; theme_override_fonts 0; font_sizes 0; colors 0; outline_size 0; binding row intact.

## Item 3 (the live probe — scene instantiated under the editor root; one probe bug caught and fixed pre-verdict)

The first pass read every node's size as 96 — the probe had looked up the THEME ITEM NAME "font" via get_theme_font_size; the item is "font_size" (the lookup fell to the theme's default_font_size 96, which also validated the variation chain's outline/ink reach). Corrected call re-ran the probe:

READ TL (HudHeader) size=64 outline=10 ROW_OK=true
READ Score (HudScore) size=96 outline=12 ROW_OK=true
READ Challenge (HudHeader) size=64 outline=10 ROW_OK=true
READ Paused (HudOverlay) size=128 outline=0 ROW_OK=true
READ Instructions_1..5 (Body) size=48 outline=0 ROW_OK=true (×5)
READ Instructions_1 ink=(0,0,0,1)=black => true

The theme-level sanity probe: theme.get_font_size/constant per variation = 64/10, 96/12, 128/0, 48/0 (+ the plain Label rows carry no size/outline shadows); the theme default font size 96.

Theme-item liveness: the variations resolve in the live engine at the node level (outline/ink constants reached the nodes in the buggy-probe pass too — the variation chain active), and the corrected pass reads every item through the same chain.
