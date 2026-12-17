extends GdUnitTestSuite
## The cast's power meter: rises, falls and locks.

const SPEED: float = 2.0
const TOLERANCE: float = 0.001


func test_starts_at_the_bottom_and_rises() -> void:
	var meter: CastMeter = CastMeter.new(SPEED)
	assert_float(meter.value).is_equal(0.0)

	meter.update(0.25)

	assert_float(meter.value).is_between(0.5 - TOLERANCE, 0.5 + TOLERANCE)


func test_turns_back_at_the_top() -> void:
	var meter: CastMeter = CastMeter.new(SPEED)

	meter.update(0.6)

	# Rose to 1 and came back 0.2.
	assert_float(meter.value).is_between(0.8 - TOLERANCE, 0.8 + TOLERANCE)


func test_turns_back_at_the_bottom_and_stays_in_range() -> void:
	var meter: CastMeter = CastMeter.new(SPEED)
	for _frame: int in 600:
		meter.update(1.0 / 60.0)
		assert_float(meter.value).is_between(0.0, 1.0)

	# In 10 s at 2 tracks/s there are 10 full cycles: back near the bottom.
	assert_float(meter.value).is_less(0.1)


func test_large_delta_keeps_the_value_inside_the_track() -> void:
	var meter: CastMeter = CastMeter.new(SPEED)

	meter.update(7.3)

	assert_float(meter.value).is_between(0.0, 1.0)


func test_lock_returns_the_value_and_freezes_the_meter() -> void:
	var meter: CastMeter = CastMeter.new(SPEED)
	meter.update(0.2)
	var expected: float = meter.value

	var power: float = meter.lock()
	meter.update(1.0)

	assert_float(power).is_equal(expected)
	assert_float(meter.value).is_equal(expected)
	assert_bool(meter.is_locked()).is_true()
