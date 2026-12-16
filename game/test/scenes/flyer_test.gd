extends GdUnitTestSuite
## Main behavior of the flyer: arrives at the boat, circles, warns and dives at the player in
## sight on the open deck, taking health.

const NIGHT_SCENE: String = "res://night/night.tscn"
const PLAYER_ON_DECK: Vector3 = Vector3(0.0, 1.0, 3.0)
const POLL_MILLIS: int = 100
const TIMEOUT_MILLIS: int = 10000


func test_flyer_dives_at_the_player_in_the_open() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var player: Player = runner.find_child("Player") as Player
	var spawner: FlyerSpawner = runner.find_child("FlyerSpawner") as FlyerSpawner
	var failures: MaintenanceFailures = (
		runner.find_child("MaintenanceFailures") as MaintenanceFailures
	)
	failures.process_mode = Node.PROCESS_MODE_DISABLED
	player.global_position = PLAYER_ON_DECK
	# Arrives close and fast, circles briefly and always chooses the player.
	spawner.spawn_distance = 9.0
	var flyer: Flyer = spawner.spawn()
	flyer.cruise_speed = 10.0
	flyer.circle_seconds_min = 0.2
	flyer.circle_seconds_max = 0.3
	flyer.player_chance = 1.0

	var waited: int = 0
	while player.health.state.current >= player.health.max_health and waited < TIMEOUT_MILLIS:
		await await_millis(POLL_MILLIS)
		waited += POLL_MILLIS

	assert_float(player.health.state.current).is_less(player.health.max_health)
