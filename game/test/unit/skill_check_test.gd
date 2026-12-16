extends GdUnitTestSuite
## Wheel QTE: hit in the zone, miss outside it and miss by time.

const SPEED: float = 1.0
const ZONE_SIZE: float = 0.2
const STEP: float = 0.01

var _rng: RandomNumberGenerator


func before_test() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.seed = 7


func test_zone_stays_away_from_the_start_and_the_end_of_the_lap() -> void:
	for seed_value: int in 50:
		_rng.seed = seed_value
		var check: SkillCheck = SkillCheck.new(_rng, SPEED, ZONE_SIZE)

		assert_float(check.zone_start).is_greater_equal(SkillCheck.MIN_ZONE_START)
		assert_float(check.zone_start + check.zone_size).is_less_equal(
			1.0 - SkillCheck.END_MARGIN + 0.0001
		)


func test_pressing_inside_the_zone_is_a_hit() -> void:
	var check: SkillCheck = SkillCheck.new(_rng, SPEED, ZONE_SIZE)
	_advance_to(check, check.zone_start + check.zone_size / 2.0)

	check.press()

	assert_int(check.state).is_equal(SkillCheck.State.HIT)


func test_pressing_before_the_zone_is_a_miss() -> void:
	var check: SkillCheck = SkillCheck.new(_rng, SPEED, ZONE_SIZE)
	_advance_to(check, check.zone_start - 0.1)

	check.press()

	assert_int(check.state).is_equal(SkillCheck.State.MISSED)


func test_pressing_after_the_zone_is_a_miss() -> void:
	var check: SkillCheck = SkillCheck.new(_rng, SPEED, ZONE_SIZE)
	_advance_to(check, minf(check.zone_start + check.zone_size + 0.03, 0.99))

	check.press()

	assert_int(check.state).is_equal(SkillCheck.State.MISSED)


func test_letting_the_lap_end_is_a_miss() -> void:
	var check: SkillCheck = SkillCheck.new(_rng, SPEED, ZONE_SIZE)

	for _step: int in 150:
		check.update(STEP)

	assert_int(check.state).is_equal(SkillCheck.State.MISSED)
	assert_float(check.marker).is_equal(1.0)


func test_nothing_changes_after_the_end() -> void:
	var check: SkillCheck = SkillCheck.new(_rng, SPEED, ZONE_SIZE)
	_advance_to(check, check.zone_start + 0.01)
	check.press()
	var state_after: SkillCheck.State = check.state
	var marker_after: float = check.marker

	check.update(1.0)
	check.press()

	assert_int(check.state).is_equal(state_after)
	assert_float(check.marker).is_equal(marker_after)


func test_zone_size_is_limited() -> void:
	assert_float(SkillCheck.new(_rng, SPEED, 5.0).zone_size).is_equal(SkillCheck.MAX_ZONE_SIZE)
	assert_float(SkillCheck.new(_rng, SPEED, 0.0).zone_size).is_equal(SkillCheck.MIN_ZONE_SIZE)


func test_faster_marker_covers_the_lap_sooner() -> void:
	var slow: SkillCheck = SkillCheck.new(_rng, 0.5, ZONE_SIZE)
	var fast: SkillCheck = SkillCheck.new(_rng, 2.0, ZONE_SIZE)

	slow.update(0.4)
	fast.update(0.4)

	assert_float(fast.marker).is_greater(slow.marker)


## Turns the marker in small steps up to the requested position, without passing it.
func _advance_to(check: SkillCheck, position: float) -> void:
	while check.marker + STEP * check.speed <= position and check.state == SkillCheck.State.RUNNING:
		check.update(STEP)
