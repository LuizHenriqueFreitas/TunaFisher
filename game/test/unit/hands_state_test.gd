extends GdUnitTestSuite
## Rules of the hands: one thing at a time among tool, journal and carried item.

var _hands: HandsState
var _mackerel: FishData


func before_test() -> void:
	_hands = HandsState.new()
	_mackerel = FishData.new()
	_mackerel.id = &"mackerel"


func test_starts_with_tool_ready() -> void:
	assert_int(_hands.mode).is_equal(HandsState.Mode.TOOL)
	assert_bool(_hands.can_use_tool()).is_true()
	assert_bool(_hands.can_take_item()).is_true()


func test_journal_toggles_open_and_closed() -> void:
	assert_bool(_hands.toggle_journal()).is_true()
	assert_int(_hands.mode).is_equal(HandsState.Mode.JOURNAL)
	assert_bool(_hands.can_use_tool()).is_false()

	assert_bool(_hands.toggle_journal()).is_true()
	assert_int(_hands.mode).is_equal(HandsState.Mode.TOOL)


func test_journal_stays_closed_while_line_is_out() -> void:
	_hands.tool_busy = true

	assert_bool(_hands.toggle_journal()).is_false()
	assert_int(_hands.mode).is_equal(HandsState.Mode.TOOL)


func test_journal_stays_closed_while_carrying() -> void:
	_hands.start_carrying(_mackerel, 1)

	assert_bool(_hands.toggle_journal()).is_false()
	assert_int(_hands.mode).is_equal(HandsState.Mode.CARRYING)


func test_carrying_needs_free_hands() -> void:
	_hands.tool_busy = true
	assert_bool(_hands.start_carrying(_mackerel, 1)).is_false()

	_hands.tool_busy = false
	_hands.toggle_journal()
	assert_bool(_hands.start_carrying(_mackerel, 1)).is_false()


func test_carrying_blocks_the_tool() -> void:
	assert_bool(_hands.start_carrying(_mackerel, 2)).is_true()

	assert_bool(_hands.is_carrying()).is_true()
	assert_bool(_hands.can_use_tool()).is_false()
	assert_object(_hands.carried_item).is_same(_mackerel)
	assert_int(_hands.carried_amount).is_equal(2)


func test_invalid_item_or_amount_is_not_carried() -> void:
	assert_bool(_hands.start_carrying(null, 1)).is_false()
	assert_bool(_hands.start_carrying(_mackerel, 0)).is_false()
	assert_bool(_hands.is_carrying()).is_false()


func test_is_carrying_item_compares_the_carried_item() -> void:
	var fuel_can: ItemData = ItemData.new()
	assert_bool(_hands.is_carrying_item(_mackerel)).is_false()

	_hands.start_carrying(_mackerel, 1)

	assert_bool(_hands.is_carrying_item(_mackerel)).is_true()
	assert_bool(_hands.is_carrying_item(fuel_can)).is_false()
	assert_bool(_hands.is_carrying_item(null)).is_false()


func test_stop_carrying_frees_the_hands() -> void:
	_hands.start_carrying(_mackerel, 1)

	_hands.stop_carrying()

	assert_int(_hands.mode).is_equal(HandsState.Mode.TOOL)
	assert_object(_hands.carried_item).is_null()
	assert_int(_hands.carried_amount).is_equal(0)


func test_changes_are_announced() -> void:
	# An array so the lambda can change the counter by reference.
	var emissions: Array[int] = [0]
	_hands.changed.connect(func() -> void: emissions[0] += 1)

	_hands.toggle_journal()
	_hands.toggle_journal()
	_hands.start_carrying(_mackerel, 1)
	_hands.stop_carrying()

	assert_int(emissions[0]).is_equal(4)


func test_starts_with_the_rod() -> void:
	assert_bool(_hands.is_tool_ready(HandsState.Tool.ROD)).is_true()
	assert_bool(_hands.is_tool_ready(HandsState.Tool.REVOLVER)).is_false()


func test_selecting_a_tool_switches_the_right_hand() -> void:
	assert_bool(_hands.select_tool(HandsState.Tool.REVOLVER)).is_true()

	assert_bool(_hands.is_tool_ready(HandsState.Tool.REVOLVER)).is_true()
	assert_bool(_hands.is_tool_ready(HandsState.Tool.ROD)).is_false()
	assert_bool(_hands.select_tool(HandsState.Tool.REVOLVER)).is_false()


func test_tool_switch_needs_the_tool_mode() -> void:
	_hands.start_carrying(_mackerel, 1)
	assert_bool(_hands.select_tool(HandsState.Tool.REVOLVER)).is_false()

	_hands.stop_carrying()
	_hands.toggle_journal()
	assert_bool(_hands.select_tool(HandsState.Tool.REVOLVER)).is_false()
	assert_int(_hands.tool).is_equal(HandsState.Tool.ROD)


func test_tool_switch_is_allowed_with_the_line_out() -> void:
	# The rod hears the switch and reels in the line; the rule just must not block it.
	_hands.tool_busy = true

	assert_bool(_hands.select_tool(HandsState.Tool.REVOLVER)).is_true()
