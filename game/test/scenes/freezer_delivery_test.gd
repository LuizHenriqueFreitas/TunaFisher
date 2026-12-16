extends GdUnitTestSuite
## Main behavior of the delivery: with a fish in hand, aiming at the freezer and pressing E
## delivers the fish to the order and empties the hands.

const NIGHT_SCENE: String = "res://night/night.tscn"
const MACKEREL: FishData = preload("res://fish/data/mackerel.tres")
## One step in front of the freezer, inside the cabin.
const IN_FRONT_OF_FREEZER: Vector3 = Vector3(-0.1, 1.0, -4.8)


func test_storing_the_carried_fish_delivers_it() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var night: Night = runner.scene() as Night
	var player: Player = runner.find_child("Player") as Player
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	var freezer: Freezer = runner.find_child("Freezer") as Freezer
	player.global_position = IN_FRONT_OF_FREEZER
	await await_millis(100)
	camera.look_at(freezer.global_position)
	player.hands.carry_item(MACKEREL)
	# Gives the interaction crosshair time to find the freezer.
	await await_millis(200)

	runner.simulate_action_pressed("interact")
	await runner.await_input_processed()

	assert_int(night.order.delivered_count(MACKEREL)).is_equal(1)
	assert_bool(player.hands.state.is_carrying()).is_false()
