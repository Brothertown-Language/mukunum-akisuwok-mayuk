# Collision-body identity probe — #27 item 4 (SC-6).
# Boots a migrated map spine headless, paints a wall cell (a delivered source
# id whose TileData carries physics polygons), drives a RigidBody2D into it,
# and asserts what node the collision signal reports.
#
# Recorded answer: the collision-body-identity evidence record in the repo's
# issue store (the docs-gap record R-5/SC-6 consumes; the constant below is
# that recorded answer).
# Tier: smoke (default always-run, seconds-scale).
extends GdUnitTestSuite

# The recorded probe answer (measured in-engine 2026-12-03; see the evidence record).
const EXPECTED_ANSWER := "TileMapLayer"

var _reported_type: String = ""


func test_collision_body_identity_probe() -> void:
	var spine: Node2D = load("res://levels/Tiles1.tscn").instantiate()
	assert_that(spine is TileMapLayer).is_true()
	auto_free(spine)
	get_tree().root.add_child(spine)
	# paint a wall cell directly on the layer: source 6 = full-wall TileData
	spine.set_cell(Vector2i(0, 0), 6, Vector2i(0, 0), 0)
	var tile_data: TileData = spine.get_cell_tile_data(Vector2i(0, 0))
	assert_that(tile_data).is_not_null()

	var body: RigidBody2D = RigidBody2D.new()
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.body_entered.connect(func(node: Node) -> void:
		if _reported_type == "":
			_reported_type = node.get_class()
	)
	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 16.0
	shape.shape = circle
	body.add_child(shape)
	auto_free(body)
	# drop the body onto the wall cell (cell center (64, 64) at 128x128)
	body.global_position = Vector2(64.0, -200.0)
	body.gravity_scale = 1.0
	get_tree().root.add_child(body)

	for _i in range(240):
		if _reported_type != "":
			break
		await get_tree().physics_frame
	# the reported surface carries the node type before timeout
	assert_that(_reported_type).is_not_empty()
	assert_that(_reported_type).is_equal(EXPECTED_ANSWER)
