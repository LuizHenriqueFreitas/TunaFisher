extends GdUnitTestSuite
## The reel's difficulty from the fish's level and the fishing power.


func test_higher_levels_have_more_qtes() -> void:
	assert_int(FightRules.qte_count(1)).is_equal(3)
	assert_int(FightRules.qte_count(3)).is_equal(5)
	assert_int(FightRules.qte_count(0)).is_equal(3)


func test_higher_levels_have_smaller_zones() -> void:
	var easy: float = FightRules.zone_size(1, 1.0)
	var hard: float = FightRules.zone_size(5, 1.0)

	assert_float(hard).is_less(easy)
	assert_float(FightRules.zone_size(100, 1.0)).is_greater_equal(FightRules.MIN_BASE_ZONE_SIZE)


func test_fishing_power_enlarges_the_zone_within_limits() -> void:
	var normal: float = FightRules.zone_size(3, 1.0)
	var boosted: float = FightRules.zone_size(3, 1.5)

	assert_float(boosted).is_greater(normal)
	assert_float(FightRules.zone_size(1, 100.0)).is_equal(SkillCheck.MAX_ZONE_SIZE)
	assert_float(FightRules.zone_size(1, 0.0)).is_equal(SkillCheck.MIN_ZONE_SIZE)


func test_higher_levels_have_faster_markers() -> void:
	assert_float(FightRules.marker_speed(4)).is_greater(FightRules.marker_speed(1))


func test_higher_levels_wait_less_between_qtes_down_to_a_floor() -> void:
	var easy: Vector2 = FightRules.wait_range(1)
	var hard: Vector2 = FightRules.wait_range(5)
	var absurd: Vector2 = FightRules.wait_range(100)

	# Vector2 stores 32-bit floats: compares with a tolerance.
	assert_float(easy.x).is_between(
		FightRules.MIN_WAIT_SECONDS - 0.001, FightRules.MIN_WAIT_SECONDS + 0.001
	)
	assert_float(hard.y).is_less(easy.y)
	assert_float(absurd.y).is_between(
		FightRules.MAX_WAIT_FLOOR_SECONDS - 0.001, FightRules.MAX_WAIT_FLOOR_SECONDS + 0.001
	)
	assert_float(absurd.y).is_greater(absurd.x)
