# The direct-instance die-face suite — #30 item 2 (SC-12, SC-3's guard case).
# Instantiates DieNode.tscn directly (no level boot) and asserts the migrated
# face path:
#   (1) d20 face — the script-assigned RectangleShape2D collider survives
#       (the 3.x extents pair threw here pre-migration, leaving the scene
#       stub's 30x30 shape in place), sized to the sprite texture's size
#       (36x36 ≠ the 30x30 stub), and the modulate branch lands;
#   (2) face-0 teardown — the dead sentinel renders nothing: no texture load
#       (the sprite keeps its last face), no throw (the missing d0.png crash,
#       [BITROT] #28).
# Tier: smoke (default always-run, seconds-scale; two direct instantiations).
extends GdUnitTestSuite


func test_d20_face_assigns_texture_sized_shape_and_modulate() -> void:
	var die: DieNode = load("res://nodes/DieNode.tscn").instantiate()
	auto_free(die)
	get_tree().root.add_child(die)
	die.value = 20
	var texture: Texture2D = load("res://graphics/dice/d20.png")
	assert_that(texture).is_not_null()
	assert_that(texture.get_size().y).is_equal(36.0)
	var shape: RectangleShape2D = die.collider.shape
	assert_that(shape is RectangleShape2D).is_true()
	assert_that(shape).is_not_null()
	assert_that(shape.size).is_equal(texture.get_size())
	assert_that(die.sprite.modulate).is_equal(Color.POWDER_BLUE)


func test_face_zero_teardown_completes_without_texture_load() -> void:
	var die: DieNode = load("res://nodes/DieNode.tscn").instantiate()
	auto_free(die)
	get_tree().root.add_child(die)
	die.value = 20
	var last_face: Texture2D = die.sprite.texture
	assert_that(last_face).is_not_null()
	assert_that(load("res://graphics/dice/d0.png")).is_null()
	die.value = 0
	# the guard resolves no texture: the sprite keeps its last face, and the
	# missing d0.png (null texture, pre-repair crash) is never loaded
	assert_that(die.sprite.texture).is_not_null()
	assert_that(die.sprite.texture).is_equal(last_face)


func test_face_zero_reassignment_completes_through_die_teardown() -> void:
	# the explode/_exit_tree assignment route: every teardown path passes a
	# value 0 through the set accessor without error (the [BITROT] #28 crash)
	var die: DieNode = load("res://nodes/DieNode.tscn").instantiate()
	auto_free(die)
	get_tree().root.add_child(die)
	die.value = 300
	die.value = 0
	assert_that(die.value).is_equal(0)
