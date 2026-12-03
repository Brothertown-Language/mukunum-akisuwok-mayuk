extends GdUnitTestSuite
## Smoke suite: project load + one core behavior (main-menu scene load).
## Instrument for #3 SC-3; tier: regression (mark-on-creation, plan item 3).

func test_project_load() -> void:
	assert_str(ProjectSettings.get_setting("application/run/main_scene")).is_equal("res://scenes/menus/main_menu/main_menu.tscn")

func test_main_menu_scene_exists() -> void:
	assert_bool(ResourceLoader.exists("res://scenes/menus/main_menu/main_menu.tscn")).is_true()

func test_main_menu_scene_loads_as_packed_scene() -> void:
	var packed_scene: PackedScene = load("res://scenes/menus/main_menu/main_menu.tscn") as PackedScene
	assert_object(packed_scene).is_not_null()
	var instance := packed_scene.instantiate() as Node
	assert_object(instance).is_not_null()
	assert_str(instance.name).is_equal("MainMenu")
	instance.free()
