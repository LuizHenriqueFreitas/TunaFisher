extends GdUnitTestSuite
## Main behavior of the storm: at the peak, the sway gets stronger and the sky closes up (more
## clouds, moon off); at the end, everything goes back to normal.

const NIGHT_SCENE: String = "res://night/night.tscn"
const STORM_SECONDS: float = 1.0
const RAMP_SECONDS: float = 0.2


func test_storm_peaks_and_then_everything_calms_down() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var storm: Storm = runner.find_child("Storm") as Storm
	var sway: BoatSway = runner.find_child("OutsideWorld") as BoatSway
	var sky_driver: SkyDriver = runner.find_child("SkyDriver") as SkyDriver
	var sky: Sky3D = runner.find_child("Sky3D") as Sky3D
	await await_millis(50)
	var clear_coverage: float = sky.sky.cumulus_coverage
	storm.settings = _immediate_storm()
	storm.roll(1, RandomNumberGenerator.new())

	await await_millis(int(STORM_SECONDS * 500.0))

	assert_bool(storm.is_active()).is_true()
	assert_float(sway.effective_intensity()).is_greater(sway.intensity)
	assert_float(sky_driver.storm_strength).is_greater(0.9)
	assert_float(sky.sky.cumulus_coverage).is_greater(clear_coverage)
	assert_float(sky.moon_energy).is_less(0.1)

	await await_millis(int(STORM_SECONDS * 1000.0))

	assert_bool(storm.is_active()).is_false()
	assert_float(sway.effective_intensity()).is_equal_approx(sway.intensity, 0.001)
	assert_float(sky_driver.storm_strength).is_equal(0.0)
	assert_float(sky.sky.cumulus_coverage).is_equal_approx(clear_coverage, 0.001)


# A certain storm, starting right away and lasting STORM_SECONDS, with short ramps.
func _immediate_storm() -> StormSettings:
	var settings: StormSettings = StormSettings.new()
	settings.first_night = 1
	settings.chance = 1.0
	settings.start_window_min = 0.0
	settings.start_window_max = 0.0
	settings.min_duration_seconds = STORM_SECONDS
	settings.max_duration_seconds = STORM_SECONDS
	settings.ramp_seconds = RAMP_SECONDS
	return settings
