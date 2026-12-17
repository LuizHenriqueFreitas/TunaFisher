extends GdUnitTestSuite
## The fish's reel: QTEs in sequence and the rule that the misses can never exceed the hits.

const STEP: float = 1.0 / 60.0
const LEVEL: int = 1

var _fish: FishData
var _fight: FishingFight


func before_test() -> void:
	_fish = FishData.new()
	_fish.level = LEVEL
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	_fight = FishingFight.new(_fish, 1.0, rng)


func test_starts_waiting_with_all_qtes_ahead() -> void:
	assert_int(_fight.state).is_equal(FishingFight.State.WAITING)
	assert_int(_fight.total).is_equal(FightRules.qte_count(LEVEL))
	assert_float(_fight.progress()).is_equal(0.0)
	assert_object(_fight.current_check).is_null()


func test_first_qte_appears_after_the_wait() -> void:
	var wait: Vector2 = FightRules.wait_range(LEVEL)
	_run(wait.x - 0.1)
	assert_int(_fight.state).is_equal(FishingFight.State.WAITING)

	_run(wait.y - wait.x + 0.2)

	assert_int(_fight.state).is_equal(FishingFight.State.CHECKING)
	assert_object(_fight.current_check).is_not_null()


func test_pressing_while_waiting_does_nothing() -> void:
	_fight.press()

	assert_int(_fight.state).is_equal(FishingFight.State.WAITING)
	assert_int(_fight.misses).is_equal(0)


func test_hitting_every_qte_catches_the_fish() -> void:
	for _qte: int in _fight.total:
		_wait_for_the_check()
		_hit_the_check()

	assert_int(_fight.state).is_equal(FishingFight.State.CAUGHT)
	assert_int(_fight.hits).is_equal(_fight.total)
	assert_float(_fight.progress()).is_equal(1.0)


func test_missing_the_first_qte_loses_the_fish() -> void:
	_wait_for_the_check()

	_miss_the_check()

	# With 0 hits, the first miss already puts the misses ahead.
	assert_int(_fight.state).is_equal(FishingFight.State.ESCAPED)


func test_a_miss_is_forgiven_while_hits_cover_it() -> void:
	_wait_for_the_check()
	_hit_the_check()
	_wait_for_the_check()

	_miss_the_check()

	# 1 hit and 1 miss: the misses do not exceed the hits.
	assert_int(_fight.state).is_equal(FishingFight.State.WAITING)
	assert_int(_fight.hits).is_equal(1)
	assert_int(_fight.misses).is_equal(1)


func test_a_second_miss_ahead_of_the_hits_loses_the_fish() -> void:
	_wait_for_the_check()
	_hit_the_check()
	_wait_for_the_check()
	_miss_the_check()
	_wait_for_the_check()

	_miss_the_check()

	assert_int(_fight.state).is_equal(FishingFight.State.ESCAPED)


func test_ending_with_balanced_hits_and_misses_still_catches() -> void:
	# Total 3: hit, miss, hit. Misses never exceed hits.
	_wait_for_the_check()
	_hit_the_check()
	_wait_for_the_check()
	_miss_the_check()
	_wait_for_the_check()
	_hit_the_check()

	assert_int(_fight.state).is_equal(FishingFight.State.CAUGHT)
	assert_int(_fight.misses).is_equal(1)


func test_letting_the_qte_run_out_counts_as_a_miss() -> void:
	_wait_for_the_check()

	_run(3.0)

	assert_int(_fight.misses).is_equal(1)
	assert_int(_fight.state).is_equal(FishingFight.State.ESCAPED)


func test_giving_up_loses_the_fish_and_nothing_changes_afterwards() -> void:
	_fight.give_up()

	assert_int(_fight.state).is_equal(FishingFight.State.ESCAPED)
	assert_bool(_fight.is_finished()).is_true()

	_run(10.0)
	_fight.press()

	assert_int(_fight.state).is_equal(FishingFight.State.ESCAPED)


func test_each_qte_is_announced_and_resolved() -> void:
	var started: Array[int] = [0]
	var results: Array[bool] = []
	_fight.check_started.connect(func(_check: SkillCheck) -> void: started[0] += 1)
	_fight.check_finished.connect(func(hit: bool) -> void: results.append(hit))

	_wait_for_the_check()
	_hit_the_check()
	_wait_for_the_check()
	_miss_the_check()

	assert_int(started[0]).is_equal(2)
	assert_array(results).is_equal([true, false])


func test_progress_grows_with_each_resolved_qte() -> void:
	_wait_for_the_check()
	_hit_the_check()

	assert_float(_fight.progress()).is_between(1.0 / 3.0 - 0.001, 1.0 / 3.0 + 0.001)


## Passes the time until the next QTE shows up.
func _wait_for_the_check() -> void:
	var guard: int = 0
	while _fight.state == FishingFight.State.WAITING and guard < 1000:
		_fight.update(STEP)
		guard += 1


## Turns the marker to the middle of the zone and clicks.
func _hit_the_check() -> void:
	var check: SkillCheck = _fight.current_check
	var middle: float = check.zone_start + check.zone_size / 2.0
	while check.marker + check.speed * STEP < middle:
		_fight.update(STEP)
	_fight.press()


## Clicks right at the start of the turn, well before the zone.
func _miss_the_check() -> void:
	_fight.press()


func _run(seconds: float) -> void:
	for _step: int in roundi(seconds / STEP):
		_fight.update(STEP)
