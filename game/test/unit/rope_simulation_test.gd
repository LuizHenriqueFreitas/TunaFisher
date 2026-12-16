extends GdUnitTestSuite
## The fishing line's Verlet rope.

const POINT_COUNT: int = 16
const GRAVITY: Vector3 = Vector3(0.0, -9.8, 0.0)
const DELTA: float = 1.0 / 60.0
const START: Vector3 = Vector3(0.0, 5.0, 0.0)
const END: Vector3 = Vector3(5.0, 5.0, 0.0)
const TOLERANCE: float = 0.01


func test_starts_straight_between_the_ends() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 5.0)

	assert_int(rope.points.size()).is_equal(POINT_COUNT)
	assert_vector(rope.points[0]).is_equal(START)
	assert_vector(rope.points[POINT_COUNT - 1]).is_equal(END)
	assert_float(rope.polyline_length()).is_between(5.0 - TOLERANCE, 5.0 + TOLERANCE)


func test_slack_rope_sags_below_the_ends() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 6.5)

	_settle(rope, START, END)

	assert_float(rope.points[POINT_COUNT / 2].y).is_less(START.y - 0.5)


func test_taut_rope_sags_far_less_than_a_slack_one() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 5.0)

	_settle(rope, START, END)

	# A taut rope still gives a little (the relaxation is not perfect), but only a little.
	assert_float(rope.points[POINT_COUNT / 2].y).is_between(START.y - 0.35, START.y + TOLERANCE)


func test_ends_stay_pinned_while_the_anchor_moves() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 6.5)
	var moved_start: Vector3 = START + Vector3(1.0, 1.0, 0.0)

	_settle(rope, moved_start, END)

	assert_vector(rope.points[0]).is_equal(moved_start)
	assert_vector(rope.points[POINT_COUNT - 1]).is_equal(END)


func test_rope_does_not_stretch_past_its_length() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 6.5)

	_settle(rope, START, END)

	# The relaxation leaves a small stretch; a 6.5 m rope does not go past ~7 m.
	assert_float(rope.polyline_length()).is_between(6.4, 7.0)


func test_shortening_the_rope_pulls_it_tighter() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 7.0)
	_settle(rope, START, END)
	var sag_before: float = START.y - rope.points[POINT_COUNT / 2].y

	rope.set_length(5.2)
	_settle(rope, START, END)

	assert_float(rope.length()).is_equal(5.2)
	assert_float(START.y - rope.points[POINT_COUNT / 2].y).is_less(sag_before)


func test_rope_settles_without_jitter_or_invalid_numbers() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 6.5)
	_settle(rope, START, END)
	var before: PackedVector3Array = rope.points.duplicate()

	rope.step(DELTA, START, END, GRAVITY)

	for index: int in POINT_COUNT:
		assert_bool(rope.points[index].is_finite()).is_true()
		assert_float(rope.points[index].distance_to(before[index])).is_less(0.02)


func test_rope_rests_on_the_floor_height() -> void:
	var rope: RopeSimulation = RopeSimulation.new(POINT_COUNT, START, END, 9.0)

	for _frame: int in 600:
		rope.step(DELTA, START, END, GRAVITY, 1.0, 24, 4.0)

	for index: int in range(1, POINT_COUNT - 1):
		assert_float(rope.points[index].y).is_greater_equal(4.0 - TOLERANCE)


func test_fewer_than_two_points_become_two() -> void:
	var rope: RopeSimulation = RopeSimulation.new(0, START, END, 5.0)

	assert_int(rope.points.size()).is_equal(2)


func _settle(rope: RopeSimulation, start: Vector3, end: Vector3) -> void:
	for _frame: int in 600:
		rope.step(DELTA, start, end, GRAVITY)
