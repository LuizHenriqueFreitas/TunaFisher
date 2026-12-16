extends GdUnitTestSuite
## Main behavior of the revolver: with it in hand, each click hits the target under the aim, and
## three shots kill a 75-health target.

const NIGHT_SCENE: String = "res://night/night.tscn"
const PLAYER_ON_DECK: Vector3 = Vector3(0.0, 1.0, 1.0)
const TARGET_POSITION: Vector3 = Vector3(0.0, 2.2, 4.0)
const TARGET_HEALTH: float = 75.0
const SHOTS_TO_KILL: int = 3
## A little more than the revolver's fire interval (0.35 s).
const MILLIS_BETWEEN_SHOTS: int = 450


func test_three_shots_kill_a_target_in_the_aim() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var night: Night = runner.scene() as Night
	var player: Player = runner.find_child("Player") as Player
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	var revolver: Revolver = runner.find_child("Revolver") as Revolver
	var target_health: Health = _add_target(night)
	player.global_position = PLAYER_ON_DECK
	player.hands.state.select_tool(HandsState.Tool.REVOLVER)
	await await_millis(100)
	camera.look_at(TARGET_POSITION)
	# Gives the target time to enter the physics space.
	await await_millis(200)

	for shot: int in SHOTS_TO_KILL:
		runner.simulate_action_pressed("primary_action")
		await await_millis(MILLIS_BETWEEN_SHOTS)

	assert_bool(target_health.is_dead()).is_true()
	assert_int(revolver.state.loaded).is_equal(revolver.capacity - SHOTS_TO_KILL)


# Test target: a 1×2×1 m Hurtbox linked to a Health, in front of the player.
func _add_target(night: Night) -> Health:
	var health: Health = Health.new()
	health.max_health = TARGET_HEALTH
	var hurtbox: Hurtbox = Hurtbox.new()
	hurtbox.health = health
	hurtbox.collision_layer = PhysicsLayers.HURTBOX
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(1.0, 2.0, 1.0)
	shape.shape = box
	hurtbox.add_child(shape)
	hurtbox.add_child(health)
	night.add_child(hurtbox)
	hurtbox.global_position = TARGET_POSITION
	return health
