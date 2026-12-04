# The un-stubbed gameplay loop driver — #30 item 4 (SC-2/3/4/5/8/9/10).
# Boots the real World-facing advance wiring (the Main.tscn $World subtree
# shape: a WorldNode driving LevelMap + Player instances, with a
# suite-provided Camera2D supplied from outside World as Main.gd does live;
# template-neutral — no menu path) and runs the core loop headless through the
# real flow:
#   die spawn (real addDie) → simulated-input pickup (DampedSpringJoint2D)
#   → contact spin-lock → move_to/enemy steering → fireball detonation chain
#   → challenge advance + score → exit-portal advance (GameSlot save) →
#   live teardown with dice in play.
# The loop-state assertions here are P5's regression anchors (the P3 seam).
# Input simulation: the Input singleton's action_press/action_release over the
# project's registered actions (the suite-doc choice; the InputEventAction
# parse route is Main's live route but needs the buffered-event flush that
# headless timing makes flaky).
# Tier: smoke (default always-run).
extends GdUnitTestSuite

const TELEPORT_TOLERANCE := Vector2(48.0, 48.0)


class LoopRecorder:
	var challenges: Array = []
	var scores: Array = []
	var next_levels: Array = []

	func watch(level_map: LevelMap) -> void:
		level_map.challenge_changed.connect(func (n: int) -> void: challenges.append(n))
		level_map.score_add.connect(func (n: int) -> void: scores.append(n))
		level_map.next_level.connect(func (n: int) -> void: next_levels.append(n))


func _boot_world() -> WorldNode:
	var world_node: WorldNode = WorldNode.new()
	world_node.name = "LoopWorld"
	auto_free(world_node)
	var camera := Camera2D.new()
	auto_free(camera)
	get_tree().root.add_child(camera)
	get_tree().root.add_child(world_node)
	world_node.camera = camera
	world_node.load_level(1)
	for _i in range(1200):
		if is_instance_valid(world_node.map) and world_node.map.mg != null \
				and is_instance_valid(world_node.player):
			break
		await get_tree().physics_frame
	assert_that(is_instance_valid(world_node.map)).is_true()
	assert_that(world_node.map.mg).is_not_null()
	assert_that(is_instance_valid(world_node.player)).is_true()
	return world_node


func _spawn_die(world_node: WorldNode) -> DieNode:
	# dice spawn through the real addDie flow: the DieTracker timer's dieTime
	# gate drives LevelMap._physics_process -> addDie -> real nextDie value
	var lm := world_node.map
	var known: Dictionary = {}
	for die in get_tree().get_nodes_in_group(Consts.GROUP_DICE):
		known[die] = true
	dieTracker.dieTime = true
	for _i in range(600):
		for die in get_tree().get_nodes_in_group(Consts.GROUP_DICE):
			if not known.has(die):
				return die
		await get_tree().physics_frame
	return null


func _teleport(world_node: WorldNode, position: Vector2) -> void:
	world_node.player.setGlobalPosition(position)
	for _i in range(240):
		if world_node.player.global_position.distance_to(position) \
				< TELEPORT_TOLERANCE.length():
			return
		await get_tree().physics_frame
	assert_that(world_node.player.global_position.distance_to(position)) \
			.is_less(48.0)


func _tap(action: String) -> void:
	# one physics frame of a pressed action: is_action_just_pressed fires for
	# the handlers running inside that same physics frame
	Input.action_press(action)
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().physics_frame


func after_test() -> void:
	for action in ["btn_x", "btn_y", "btn_a", "right", "left", "up", "down",
			"move_to"]:
		Input.action_release(action)


func test_die_spawns_through_the_real_flow_with_texture_sized_collider() -> void:
	var world_node := await _boot_world()
	var die := await _spawn_die(world_node)
	assert_that(die).is_not_null()
	# SC-8 (spawn half): real addDie flow, driver-observed face
	assert_that(die.value).is_greater(0)
	# SC-2: the script-assigned ColliderShape2D full size equals the
	# rendered texture's size
	var shape: RectangleShape2D = die.collider.shape
	assert_that(shape is RectangleShape2D).is_true()
	assert_that(shape.size).is_equal(die.sprite.texture.get_size())


func test_simulated_pickup_attaches_a_carried_die() -> void:
	var world_node := await _boot_world()
	var die := await _spawn_die(world_node)
	assert_that(die).is_not_null()
	# place the die inside the player's pickup-ray beam: a Down ray's endpoint
	var ray: RayCast2D = null
	for r in world_node.player.rays:
		var local: Vector2 = r.target_position
		if local.y > 0 and absf(r.rotation) < 0.1:
			ray = r
			break
	assert_that(ray).is_not_null()
	for _attempt in range(3):
		# hold the die in the beam: a RigidBody2D's body transform sync
		# overwrites a node-side position set every physics step, so the
		# teleport rides a freeze -> set -> tap -> unfreeze window
		# (gravity 200 drags it ~0.05 px per frame at 60 Hz — deep inside
		# the beam for the tap duration)
		die.freeze = true
		die.global_position = ray.to_global(ray.target_position * 0.9)
		Input.action_press("btn_x")
		await get_tree().physics_frame
		Input.action_release("btn_x")
		await get_tree().physics_frame
		die.freeze = false
		if not world_node.player.items.is_empty():
			break
	# SC-8 (pickup): the DampedSpringJoint2D binds and the die carries
	assert_that(world_node.player.items.is_empty()).is_false()
	assert_that(world_node.player.items.has(die)).is_true()
	assert_that(is_instance_valid(die.joint)).is_true()
	assert_that(die.joint.node_a).is_equal(world_node.player.get_path())
	assert_that(die.joint.node_b).is_equal(die.get_path())
	# the joint holds under one more physics step: the carried die's position
	# is spring-constrained around the player
	for _i in range(6):
		await get_tree().physics_frame
	assert_that(is_instance_valid(die.joint)).is_true()


func test_wall_contact_keeps_the_player_spin_locked() -> void:
	var world_node := await _boot_world()
	var lm := world_node.map
	# find a painted wall cell (source id 0-15 carries wall physics)
	var wall_cell := Vector2i(-1, -1)
	for y in range(0, lm.mg.height):
		for x in range(0, lm.mg.width):
			var s: int = lm.map.get_cell_source_id(Vector2i(x, y))
			if s >= 0 and s <= 15:
				wall_cell = Vector2i(x, y)
				y = lm.mg.height
				break
	assert_that(wall_cell != Vector2i(-1, -1)).is_true()
	var tile_size: Vector2 = lm.map.tile_set.tile_size
	# approach the wall from the path cell two tiles to its left
	var start: Vector2 = lm.map.map_to_local(wall_cell + Vector2i(-2, 0))
	await _teleport(world_node, start)
	var rotation_before: float = world_node.player.rotation
	Input.action_press("right")
	for _i in range(60):
		await get_tree().physics_frame
	Input.action_release("right")
	# SC-4: spin-lock — rotation unchanged while impulse movement drives the
	# player into the wall
	assert_that(absf(world_node.player.rotation - rotation_before)).is_less(0.01)
	# position driven: the player crossed into the wall's cell from its start
	assert_that(world_node.player.global_position.x).is_greater(start.x + tile_size.x * 0.5)


func test_steering_sites_point_toward_their_waypoints() -> void:
	# enemy pathing steering: the first waypoint accelerates the body toward it
	var enemy: EnemySparklingFireball = PackedScenes.EnemySparklingFireball.instantiate()
	enemy.impulse_scale = 1.0
	auto_free(enemy)
	get_tree().root.add_child(enemy)
	enemy.global_position = Vector2(1000, 1000)
	var way_point := Vector2(1300, 1000)
	enemy.world_path = PackedVector2Array([way_point])
	var start: Vector2 = enemy.global_position
	for _i in range(40):
		await get_tree().physics_frame
	var enemy_motion: Vector2 = enemy.global_position - start
	# SC-5 (enemy): the steering impulse drives the body toward the waypoint
	assert_that(enemy_motion.x).is_greater(24.0)
	assert_that(absf(enemy_motion.y)).is_less(48.0)

	# player move_to aim: impulse motion points toward the waypoint the code
	# reads (get_global_mouse_position() over the suite camera's canvas)
	var world_node := await _boot_world()
	var camera: Camera2D = world_node.camera
	camera.position_smoothing_enabled = false
	camera.position = world_node.player.global_position + Vector2(960, 540)
	camera.make_current()
	await get_tree().physics_frame
	await get_tree().physics_frame
	var mouse_wp: Vector2 = world_node.player.get_global_mouse_position()
	var start_pos: Vector2 = world_node.player.global_position
	var toward: Vector2 = (mouse_wp - start_pos)
	assert_that(toward.length()).is_greater(1.0)
	Input.action_press("move_to")
	for _i in range(30):
		await get_tree().physics_frame
	Input.action_release("move_to")
	var motion: Vector2 = world_node.player.global_position - start_pos
	# SC-5 (player): motion points toward the waypoint (positive projection)
	assert_that(motion.dot(toward.normalized())).is_greater(8.0)


func test_fireball_chain_advances_challenge_and_score() -> void:
	var world_node := await _boot_world()
	var lm := world_node.map
	var recorder := LoopRecorder.new()
	recorder.watch(lm)
	var die := await _spawn_die(world_node)
	assert_that(die).is_not_null()
	# driver-controlled face through the real setter: the chain must sum to
	# the current challenge for the advance path
	for _i in range(9):
		if lm.currentChallenge in dieTracker.valid_die_faces:
			break
		lm.nextChallenge()
	var challenge_before: int = lm.currentChallenge
	die.value = challenge_before
	# the real detonation contact path: a PlayerFireball entering the die
	# calls explode(true) through the scene-wired contact handler
	var fireball: PlayerFireballNode = PackedScenes.PlayerFireball.instantiate()
	auto_free(fireball)
	get_tree().root.add_child(fireball)
	fireball.global_position = die.global_position + Vector2(48, 0)
	fireball.apply_impulse(Vector2.LEFT * 1000, Vector2.ZERO)
	# the chain-handling math fires when the explosions finish
	for _i in range(1200):
		if not recorder.scores.is_empty():
			break
		await get_tree().physics_frame
	# SC-9: the chain matched the challenge — the tracker advanced it and
	# scored the matching chain
	assert_that(recorder.scores.is_empty()).is_false()
	var in_chain: int = challenge_before
	# one die exploded through the fireball chain: inChainCount is the count
	# of dice in chained_explosions (1), so the score is the chain value itself
	assert_that(recorder.scores[0]).is_equal(in_chain)
	assert_that(lm.currentChallenge).is_not_equal(challenge_before)
	assert_that(recorder.challenges.back()).is_equal(lm.currentChallenge)


func test_contact_signal_handlers_receive_the_4x_payload_in_live_traffic() -> void:
	# R-5's no-dropped-connection claim: the enemy's body_shape_entered
	# handler receives the 4.x payload (RID first argument) and its explode
	# check runs on real contact traffic. Discriminator: body_entered is
	# disconnected for the scenario, so a clean explode can only come through
	# the shape handler (pre-migration the RID->int conversion threw and the
	# handler never executed).
	var enemy: EnemySparklingFireball = PackedScenes.EnemySparklingFireball.instantiate()
	enemy.impulse_scale = 1.0
	auto_free(enemy)
	get_tree().root.add_child(enemy)
	enemy.global_position = Vector2(2000, 1000)
	enemy.disconnect("body_entered", Callable(enemy, "_body_entered"))
	var impact := RigidBody2D.new()
	auto_free(impact)
	var impact_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 12.0
	impact_shape.shape = circle
	impact.add_child(impact_shape)
	var particles_before: int = get_tree().root.get_children().size()
	get_tree().root.add_child(impact)
	impact.global_position = Vector2(2000, 940)
	for _i in range(400):
		if not is_instance_valid(enemy) or not enemy.is_inside_tree():
			break
		await get_tree().physics_frame
	# the contact ran through the shape handler: the non-TileMap body's
	# explode check fired and the enemy detonated (exploded + freed)
	assert_that(is_instance_valid(enemy)).is_false()
	assert_that(get_tree().root.get_children().size()).is_greater(particles_before)


func test_exit_portal_advance_saves_the_slot_and_loads_the_next_level() -> void:
	var world_node := await _boot_world()
	var lm := world_node.map
	var old_map: LevelMap = lm
	var recorder := LoopRecorder.new()
	recorder.watch(lm)
	var portal_fired: bool = false
	lm.placeExitPortal()
	var placed: FloorPortal = null
	for portal in lm.itemsGroup.get_children():
		if portal is FloorPortal:
			portal_fired = true
			placed = portal
			world_node.player.setGlobalPosition(portal.global_position)
	assert_that(portal_fired).is_true()
	for _i in range(240):
		if not recorder.next_levels.is_empty():
			break
		await get_tree().physics_frame
	assert_that(recorder.next_levels.is_empty()).is_false()
	assert_that(recorder.next_levels[0]).is_equal(1)
	# the World-facing advance wiring: next_level writes the GameSlot file
	# with the advanced level/score, then loads the next level
	var expected_file: String = GameSlot.new(world_node.slot).file()
	for _i in range(1200):
		if world_node.level == 2:
			break
		await get_tree().physics_frame
	assert_that(world_node.level).is_equal(2)
	var saved: String = FileAccess.get_file_as_string(expected_file)
	print("DIAG portal: file=", expected_file, " exists=", FileAccess.file_exists(expected_file), " content=", saved, " world_level=", world_node.level, " next_levels=", recorder.next_levels, " score=", world_node.score)
	var parsed: Dictionary = JSON.parse_string(saved)
	# JSON numbers parse to floats in Godot
	assert_that(parsed["level"]).is_equal(2.0)
	assert_that(parsed.has("score")).is_true()
	# the next level loads: a fresh map instance generated through the wiring
	for _i in range(600):
		if is_instance_valid(world_node.map) and world_node.map != old_map \
				and world_node.map.mg != null:
			break
		await get_tree().physics_frame
	assert_that(world_node.map == old_map).is_false()
	assert_that(world_node.map.mg).is_not_null()
	assert_that(FileAccess.file_exists(expected_file)).is_true()


func test_live_level_teardown_with_dice_in_play_completes_clean() -> void:
	var world_node := await _boot_world()
	var die := await _spawn_die(world_node)
	assert_that(die).is_not_null()
	# the live teardown path: the map (dice in play) freed through the real
	# World teardown flow — the face-0 guard resolves no texture ([BITROT]
	# #28's live-path half)
	world_node.map.queue_free()
	for _i in range(240):
		if get_tree().get_nodes_in_group(Consts.GROUP_DICE).is_empty():
			break
		await get_tree().physics_frame
	assert_that(get_tree().get_nodes_in_group(Consts.GROUP_DICE).is_empty()) \
			.is_true()
	# the freed die's exit ran through value 0 into set_die_face without
	# error: gdUnit's error count is the instrument (suite exit 0)