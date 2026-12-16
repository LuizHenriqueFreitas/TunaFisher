extends GdUnitTestSuite
## Main behavior of the difficulty: an advanced night starts with a smaller battery and a higher
## storm chance than the first.

const NIGHT_SCENE: String = "res://night/night.tscn"
const LATE_NIGHT: int = 5
const BASE_BATTERY_SECONDS: float = 90.0


func test_late_night_is_harder_than_the_first() -> void:
	# Created by hand to receive the number before _ready; auto_free frees it at the end of the
	# test.
	var night: Night = auto_free((load(NIGHT_SCENE) as PackedScene).instantiate()) as Night
	night.night_number = LATE_NIGHT
	var runner: GdUnitSceneRunner = scene_runner(night)
	var player: Player = runner.find_child("Player") as Player
	var storm: Storm = runner.find_child("Storm") as Storm
	await await_millis(50)

	var battery: float = DifficultyRules.value(night.difficulty.flashlight_battery, LATE_NIGHT)
	assert_float(player.flashlight.battery_seconds).is_less(BASE_BATTERY_SECONDS)
	assert_float(player.flashlight.battery_seconds).is_equal_approx(
		BASE_BATTERY_SECONDS * battery, 0.01
	)
	assert_float(storm.settings.chance).is_greater(0.5)
	# The shared .tres keeps the base chance.
	assert_float((load("res://night/storm_settings.tres") as StormSettings).chance).is_equal(0.5)
