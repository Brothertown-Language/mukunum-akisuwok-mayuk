# Item 5 — project.godot settings mapping table (recorded basis)

Every migrated row: source key → landing key/value → basis. Generated from the
source `project.godot` (read live 2026-12-03), the converter's observed rows
(`converter-validate-scratch.txt`), the research card, and the regenerated
4.7 importer params (scratch sidecars). The landing merge applies exactly
these rows; `check_p1_spine.py --settings` verifies the landing file against
this table. The `[autoload]` block (Item 10's surface) and the `[input]`
section (Item 6's surface) are outside this table. `config/name` and
`run/main_scene` stay the delivered baseline's (recorded as baseline-owned,
not migrated).

```tsv
window/size/width	window/size/viewport_width	1920	converter-auto (observed rename row)
window/size/height	window/size/viewport_height	1080	converter-auto (observed rename row)
window/size/fullscreen	window/size/mode	3	manual (trap row 8): 3.x fullscreen bool -> 4.x mode enum at the parity value (4.x Fullscreen); the bool key has no 4.x home
window/size/test_width	window/size/window_width_override	1920	converter-auto (observed rename row)
window/size/test_height	window/size/window_height_override	1080	converter-auto (observed rename row)
window/dpi/allow_hidpi	window/dpi/allow_hidpi	true	same-key carry (4.x key exists)
window/vsync/use_vsync	window/vsync/vsync_mode	0	converter-auto key rename + manual value fix (the converter left bool false on the enum key; 0 = Disabled, the source's parity value)
window/vsync/vsync_via_compositor	<dropped>	-	manual drop (no 4.x key; the research card lists it deleted)
window/stretch/mode	window/stretch/mode	"canvas_items"	manual (trap row 8): value 2d -> canvas_items
window/stretch/aspect	window/stretch/aspect	"keep"	same-key carry (4.x enum value)
quality/driver/fallback_to_gles2	<dropped>	-	manual drop (3.x GLES2 fallback gone in 4.x)
quality/intended_usage/framebuffer_allocation	<dropped>	-	manual drop (no 4.x row; the mobile framebuffer tuning has no direct 4.x key)
quality/intended_usage/framebuffer_allocation.mobile	<dropped>	-	manual drop (variant of the above)
2d/snapping/use_gpu_pixel_snap	2d/snap/snap_2d_vertices_to_pixel	true	manual (trap row 8): 3.x GPU pixel snap = vertex snapping
quality/2d/use_pixel_snap	2d/snap/snap_2d_transforms_to_pixel	true	manual (trap row 8): 3.x pixel snap = transform snapping
quality/2d/use_transform_snap	<dropped>	-	manual drop (no 4.x equivalent)
quality/2d/use_camera_snap	<dropped>	-	manual drop (no 4.x equivalent)
vram_compression/import_etc	textures/vram_compression/import_etc	true	path rename (4.x rendering/textures subtree)
environment/default_clear_color	environment/defaults/default_clear_color	Color( 0, 0, 0, 1 )	converter-auto (observed rename row)
environment/default_environment	environment/defaults/default_environment	"res://default_env.tres"	converter-auto (observed rename row)
2d/default_gravity	2d/default_gravity	200	same-key carry ([physics])
gdscript/warnings/unsafe_property_access	gdscript/warnings/unsafe_property_access	true	same-key carry ([debug])
gdscript/warnings/unsafe_method_access	gdscript/warnings/unsafe_method_access	true	same-key carry ([debug])
gdscript/warnings/unsafe_cast	gdscript/warnings/unsafe_cast	true	same-key carry ([debug])
gdscript/warnings/unsafe_call_argument	gdscript/warnings/unsafe_call_argument	true	same-key carry ([debug])
gdscript/warnings/native_method_override	gdscript/warnings/native_method_override	1	posture row (source-absent; import-bar-forced): the 3.x corpus defines intentional native-shadow wrappers (set_visible/queue_free); warn level preserves visibility while meeting the loadability bar - grounds in discovery-record.md
pointing/emulate_touch_from_mouse	pointing/emulate_touch_from_mouse	true	same-key carry ([input_devices])
config/description	config/description	"Cherokee Numbers Maze"	same-key carry ([application]; content canonicalization stays with the founding record's later gated content spec)
boot_splash/image	boot_splash/image	"res://graphics/splash/logo.png"	same-key carry
boot_splash/minimum_display_time	boot_splash/minimum_display_time	3	same-key carry
config/quit_on_go_back	config/quit_on_go_back	false	same-key carry
config/icon	config/icon	"res://assets/icons/Android-512x512-alt.png"	same-key carry (the path sits under the source's gdignored design archive - parity-known behavior in both engine lines, recorded)
importer_defaults/texture:compress/mode	importer_defaults:texture:compress/mode	0	same-key carry (4.7 importer param observed)
importer_defaults/texture:compress/lossy_quality	importer_defaults:texture:compress/lossy_quality	0.7	same-key carry (observed)
importer_defaults/texture:compress/normal_map	importer_defaults:texture:compress/normal_map	0	same-key carry (observed)
importer_defaults/texture:compress/hdr_mode	importer_defaults:texture:compress/hdr_compression	0	name+value map (3.x hdr_mode 0 -> 4.x hdr_compression 0 = disabled parity; the regenerated default is 1)
importer_defaults/texture:detect_3d	importer_defaults:texture:detect_3d/compress_to	0	name+value map (3.x false -> 4.x 0 = Disabled)
importer_defaults/texture:flags/mipmaps	importer_defaults:texture:mipmaps/generate	false	name+value map (observed 4.x key; regenerated default false = parity)
importer_defaults/texture:process/HDR_as_SRGB	importer_defaults:texture:process/hdr_as_srgb	false	case rename (observed 4.x key)
importer_defaults/texture:process/fix_alpha_border	importer_defaults:texture:process/fix_alpha_border	true	same-key carry (observed)
importer_defaults/texture:process/premult_alpha	importer_defaults:texture:process/premult_alpha	false	same-key carry (observed)
importer_defaults/texture:size_limit	importer_defaults:texture:process/size_limit	0	path rename (observed 4.x key)
importer_defaults/texture:compress/bptc_ldr	<dropped>	-	absent from the 4.7 regenerated param set (observed)
importer_defaults/texture:flags/anisotropic	<dropped>	-	manual drop (4.x anisotropic is material-side)
importer_defaults/texture:flags/filter	<dropped>	-	manual drop (4.x filtering is material-side)
importer_defaults/texture:flags/repeat	<dropped>	-	manual drop (4.x repeat is material-side)
importer_defaults/texture:flags/srgb	<dropped>	-	manual drop (4.x color space is automatic)
importer_defaults/texture:stream	<dropped>	-	manual drop (no 4.x texture stream option)
importer_defaults/ogg_vorbis:loop	importer_defaults:ogg_vorbis:loop	false	same-key carry (observed)
importer_defaults/ogg_vorbis:loop_offset	importer_defaults:ogg_vorbis:loop_offset	0	same-key carry (observed)
importer_defaults/texture:svg/scale	importer_defaults:texture:svg/scale	1.0	same-key carry (svg importer key)
```

Notes:
- The source's `default_bus_layout.tres` lands as a file; 4.x reads
  `res://default_bus_layout.tres` by default - no settings row needed.
- The `[layer_names]` block carries verbatim (same keys in 4.x).
- The `svg/scale` row rides `importer_defaults` with the texture subsection
  form 4.x writes (`svg/scale` is its importer's param).
