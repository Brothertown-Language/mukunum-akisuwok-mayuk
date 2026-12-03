# The migrated-spine driver — #27 item 10 (SC-3/SC-4/SC-5).
# Boots the migrated LevelMap spine headlessly over a deterministic generated
# level and asserts the three behavioral claims:
#   (1) paint parity — the painted cell inventory matches the expectation the
#       recorded tile-id mapping and the 3.x painting semantics derive;
#   (2) wall contact — a RigidBody2D driven into the painted maze reports
#       contact against the layer's wall-cell physics;
#   (3) portal centers — a portal's world position equals map_to_local of its
#       cell (the 4.x center semantics).
# Tier: smoke (default always-run, seconds-scale).
extends GdUnitTestSuite

const LEVEL := 1


## Test stub: the die-spawn tail of generate() is P3's gameplay surface and a
## pre-existing DieNode teardown defect fires on any die removal (face-0
## re-render against the missing d0.png — filed [BITROT] record). The driver
## stubs the tracker's nextDie to return 0 (addDie's value<1 guard) so the
## spine's painting/portals path is exercised without spawning dice.
class NoSpawnDieTracker extends DieTracker:
	func nextDie(_current_challenge: int) -> int:
		dieTime = false
		return 0

	func resetDieTime() -> void:
		pass


func _boot_spine() -> LevelMap:
	var level_map: LevelMap = load("res://levels/LevelMap.tscn").instantiate()
	auto_free(level_map)
	level_map.level = LEVEL
	dieTracker.set_script(NoSpawnDieTracker)
	get_tree().root.add_child(level_map)
	level_map.generate()
	return level_map


func _restore_dieTracker() -> void:
	dieTracker.set_script(load("res://scripts/dice/DieTracker.gd"))


func after_test() -> void:
	_restore_dieTracker()


func _expected_inventory(mg: MazeGenerator) -> Dictionary:
	var expected: Dictionary = {}
	for y in range(0, mg.height):
		for x in range(0, mg.width):
			var wall = (mg.maze[x][y] as MazeGenerator.MazeCell).wall
			var ix: int = 0
			if wall.n:
				ix |= 1
			if wall.e:
				ix |= 2
			if wall.s:
				ix |= 4
			if wall.w:
				ix |= 8
			expected[Vector2i(x, y)] = LevelMap.TILE_ID_MAPPING[ix]
	for x in range(0, mg.width):
		expected[Vector2i(x, -1)] = LevelMap.TILE_ID_MAPPING[16]
		expected[Vector2i(x, mg.height)] = LevelMap.TILE_ID_MAPPING[18]
	for y in range(0, mg.height):
		expected[Vector2i(-1, y)] = LevelMap.TILE_ID_MAPPING[19]
		expected[Vector2i(mg.width, y)] = LevelMap.TILE_ID_MAPPING[17]
	for corner in [
		[Vector2i(-1, -1), 20],
		[Vector2i(mg.width, -1), 21],
		[Vector2i(-1, mg.height), 22],
		[Vector2i(mg.width, mg.height), 23],
	]:
		expected[corner[0]] = LevelMap.TILE_ID_MAPPING[corner[1]]
	return expected


func test_painted_inventory_matches_the_recorded_mapping() -> void:
	var level_map := _boot_spine()
	var map: TileMapLayer = level_map.map
	var expected := _expected_inventory(level_map.mg)
	assert_that(expected.size()).is_greater(0)
	var used: Array = map.get_used_cells()
	assert_that(used.size()).is_equal(expected.size())
	for cell: Vector2i in expected:
		var want: Array = expected[cell]
		assert_that(map.get_cell_source_id(cell)).is_equal(want[0])
		assert_that(map.get_cell_atlas_coords(cell)).is_equal(want[1])
		assert_that(map.get_cell_alternative_tile(cell)).is_equal(want[2])



func test_wall_contact_reports_against_the_layer() -> void:
	var level_map := _boot_spine()
	var map: TileMapLayer = level_map.map
	# find a painted wall cell (source id 0-15 carries wall physics)
	var wall_cell := Vector2i(-1, -1)
	for y in range(0, level_map.mg.height):
		for x in range(0, level_map.mg.width):
			var s: int = map.get_cell_source_id(Vector2i(x, y))
			if s >= 0 and s <= 15:
				wall_cell = Vector2i(x, y)
				y = level_map.mg.height
				break
	assert_that(wall_cell != Vector2i(-1, -1)).is_true()
	var center: Vector2 = map.to_global(map.map_to_local(wall_cell))
	var reported: Array = []
	var body: RigidBody2D = RigidBody2D.new()
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.body_entered.connect(func(node: Node) -> void: reported.append(node.get_class()))
	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 16.0
	shape.shape = circle
	body.add_child(shape)
	body.position = center + Vector2(0, -256.0)
	auto_free(body)
	get_tree().root.add_child(body)
	body.linear_velocity = Vector2(0, 64.0)
	for _i in range(240):
		if not reported.is_empty():
			break
		await get_tree().physics_frame
	assert_that(reported.is_empty()).is_false()
	assert_that(reported[0]).is_equal("TileMapLayer")



func test_portal_world_positions_are_cell_centers() -> void:
	var level_map := _boot_spine()
	var mg: MazeGenerator = level_map.mg
	var expected_centers: Array = []
	for p in mg.portals:
		if p is Vector2:
			expected_centers.append(level_map.map.map_to_local(p))
	assert_that(level_map.portals.size()).is_greater(0)
	assert_that(level_map.portals.size()).is_equal(expected_centers.size())
	for i in range(expected_centers.size()):
		assert_that(Vector2(level_map.portals[i])).is_equal_approx(
			Vector2(expected_centers[i]), Vector2(0.01, 0.01))

