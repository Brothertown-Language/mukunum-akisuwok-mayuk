extends GdUnitTestSuite
## P1 registration probe (ticket #11): the conversion's four game autoloads
## register beside the template layer in the source's declaration order, and
## the project they boot is the one this suite runs in — reaching any test at
## all proves the registration and boot phase completed. Tier: smoke
## (mark-on-creation, plan item 10).

const EXPECTED_AUTOLOADS := [
	"MCPRuntimeProbe",
	"AppConfig",
	"SceneLoader",
	"ProjectMusicController",
	"ProjectUISoundController",
	"dieTracker",
	"consts",
	"numberAudio",
	"PackedScenes",
]

func test_autoloads_register_in_declaration_order() -> void:
	var root_names := PackedStringArray()
	for child in get_tree().root.get_children():
		root_names.append(child.name)
	var positions := []
	for expected in EXPECTED_AUTOLOADS:
		assert_array(Array(root_names)).contains([expected])
		positions.append(Array(root_names).find(expected))
	# strictly increasing positions = the nine register in the declaration order
	for i in range(1, positions.size()):
		assert_bool(positions[i] > positions[i - 1]).is_true()

func test_game_autoloads_boot_live() -> void:
	# the four game autoloads are live scene-tree instances at boot (their
	# scripts executed during registration without an error)
	for expected in ["dieTracker", "consts", "numberAudio", "PackedScenes"]:
		var node := get_tree().root.get_node_or_null(NodePath(expected))
		assert_object(node).is_not_null()
