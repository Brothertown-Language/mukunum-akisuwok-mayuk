extends SceneTree
# P1 migration utility (ticket #11): re-saves the conversion's corpus scenes
# and resources at the current scene/resource format. The 3to4 converter
# text-transforms only, so on-disk headers stay format=2 after its token
# migration; this pass loads each corpus scene/resource and ResourceSaver
# saves it in place, lifting the format header (SC-9).
# One-pass tool, headless: godot --headless --script res://tools/upgrade_scene_formats.gd --path .
# The project's assets/ directory is the source's design archive under a
# .gdignore (the source's own choice); its non-resource files are engine-
# invisible and carry no .tscn/.tres, so it is intentionally not walked.
# The three root-level .tres (default_bus_layout, default_env,
# world_environment) join the pass; NumbersMaze.gd is a script (not a saved
# resource form).
const DIRS := ["audio", "enemies", "fonts", "gamepad", "graphics", "levels", "main", "misc", "nodes", "player", "scripts", "text", "themes", "ui"]
const ROOT_FILES := ["res://default_bus_layout.tres", "res://default_env.tres", "res://world_environment.tres"]

func _init() -> void:
	var count := 0
	var failed := 0
	for d in DIRS:
		for p in _collect("res://" + d):
			var res := load(p)
			if res == null:
				print("LOAD-FAIL ", p)
				failed += 1
				continue
			var err := ResourceSaver.save(res, p)
			if err != OK:
				print("SAVE-FAIL ", p, " err=", err)
				failed += 1
			else:
				count += 1
	for p in ROOT_FILES:
		var res := load(p)
		if res == null:
			print("LOAD-FAIL ", p)
			failed += 1
			continue
		var err := ResourceSaver.save(res, p)
		if err != OK:
			print("SAVE-FAIL ", p, " err=", err)
			failed += 1
		else:
			count += 1
	print("re-saved ", count, " corpus resources; failures: ", failed)
	quit(1 if failed > 0 else 0)

func _collect(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	var d := DirAccess.open(dir)
	if d == null:
		return out
	d.list_dir_begin()
	var f := d.get_next()
	while f != "":
		var full := dir + "/" + f
		if d.current_is_dir():
			if not f.begins_with("."):
				out.append_array(_collect(full))
		elif f.ends_with(".tscn") or f.ends_with(".tres"):
			out.append(full)
		f = d.get_next()
	return out
