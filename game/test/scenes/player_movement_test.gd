extends GdUnitTestSuite
## Main behavior of the movement: holding move_forward makes the player walk forward.

const PLAYER_SCENE: PackedScene = preload("res://player/player.tscn")
const FLOOR_SIZE: Vector3 = Vector3(50.0, 1.0, 50.0)
const WORLD_LAYER: int = 1


func test_walks_forward_while_holding_move_forward() -> void:
	var runner: GdUnitSceneRunner = scene_runner(auto_free(_create_world()))
	var player: Player = runner.find_child("Player") as Player
	# Lets the player settle on the ground before measuring.
	await await_millis(200)
	var start: Vector3 = player.global_position

	runner.simulate_action_press("move_forward")
	await await_millis(1000)
	runner.simulate_action_release("move_forward")

	var moved: Vector3 = player.global_position - start
	# At 3.5 m/s, about 3 m in 1 s; the range absorbs the imprecision of real time.
	assert_float(-moved.z).is_between(2.0, 4.5)
	assert_float(absf(moved.x)).is_less(0.1)
	assert_float(player.global_position.y).is_between(-0.05, 0.1)


func test_sprinting_covers_more_ground_than_walking() -> void:
	var runner: GdUnitSceneRunner = scene_runner(auto_free(_create_world()))
	var player: Player = runner.find_child("Player") as Player
	await await_millis(200)
	var start: Vector3 = player.global_position

	runner.simulate_action_press("sprint")
	runner.simulate_action_press("move_forward")
	await await_millis(1000)
	runner.simulate_action_release("move_forward")
	runner.simulate_action_release("sprint")

	# At 3.5 m/s × 1.6 = 5.6 m/s; in 1 s with the acceleration, well above the walking maximum.
	assert_float(-(player.global_position - start).z).is_between(4.0, 6.2)


func test_jump_leaves_the_floor_and_lands_again() -> void:
	var runner: GdUnitSceneRunner = scene_runner(auto_free(_create_world()))
	var player: Player = runner.find_child("Player") as Player
	await await_millis(200)

	runner.simulate_action_press("jump")
	await await_millis(100)
	runner.simulate_action_release("jump")
	var peak: float = 0.0
	for _step: int in 20:
		await await_millis(30)
		peak = maxf(peak, player.global_position.y)

	# Half-Life 2's jump: 0.53 m high with gravity 15.24.
	assert_float(peak).is_between(0.4, 0.65)
	await await_millis(800)
	assert_float(player.global_position.y).is_between(-0.05, 0.1)


func test_crouch_in_the_air_keeps_the_eyes_up() -> void:
	var runner: GdUnitSceneRunner = scene_runner(auto_free(_create_world()))
	var player: Player = runner.find_child("Player") as Player
	var head: Node3D = player.find_child("Head") as Node3D
	await await_millis(200)
	var standing_eye: float = head.position.y

	runner.simulate_action_press("jump")
	await await_millis(60)
	runner.simulate_action_release("jump")
	runner.simulate_action_press("crouch")
	await await_millis(150)
	var eye_in_the_air: float = head.position.y
	await await_millis(800)
	var eye_after_landing: float = head.position.y
	runner.simulate_action_release("crouch")

	assert_float(eye_in_the_air).is_between(standing_eye - 0.05, standing_eye + 0.05)
	# Holding crouch on landing crouches.
	assert_float(eye_after_landing).is_between(0.7, 1.0)


func test_crouching_lowers_the_eyes_and_standing_restores_them() -> void:
	var runner: GdUnitSceneRunner = scene_runner(auto_free(_create_world()))
	var player: Player = runner.find_child("Player") as Player
	var head: Node3D = player.find_child("Head") as Node3D
	await await_millis(200)
	var standing_eye: float = head.position.y

	runner.simulate_action_press("crouch")
	await await_millis(500)
	var crouched_eye: float = head.position.y
	runner.simulate_action_release("crouch")
	await await_millis(500)

	assert_float(crouched_eye).is_between(0.7, 1.0)
	assert_float(head.position.y).is_between(standing_eye - 0.05, standing_eye + 0.05)


func _create_world() -> Node3D:
	var world: Node3D = Node3D.new()
	var floor_body: StaticBody3D = StaticBody3D.new()
	floor_body.collision_layer = WORLD_LAYER
	var floor_shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = FLOOR_SIZE
	floor_shape.shape = box
	floor_shape.position = Vector3(0.0, -FLOOR_SIZE.y / 2.0, 0.0)
	floor_body.add_child(floor_shape)
	world.add_child(floor_body)
	var player: Player = PLAYER_SCENE.instantiate() as Player
	world.add_child(player)
	return world
