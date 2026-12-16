extends GdUnitTestSuite
## Main behavior of the pause: during the night, Esc pauses the game and opens the menu; quitting to
## the menu unpauses, pays the run's points (the delivered fish) and asks to go back to the main
## menu.

const RUN_SCENE: String = "res://run/run.tscn"
const TEST_SAVE_PATH: String = "user://test_pause_quit_meta.cfg"
const MACKEREL: FishData = preload("res://fish/data/mackerel.tres")
const DELIVERED_FISH: int = 2


func before_test() -> void:
	MetaProgress.use_save_path(TEST_SAVE_PATH)


func after_test() -> void:
	# A test that fails midway must not leave the tree paused for the next ones.
	Engine.get_main_loop().paused = false
	MetaProgress.use_save_path(MetaProgress.DEFAULT_SAVE_PATH)
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(TEST_SAVE_PATH)


func test_pausing_and_quitting_pays_the_points() -> void:
	var runner: GdUnitSceneRunner = scene_runner(RUN_SCENE)
	var run: Run = runner.scene() as Run
	var pause_menu: PauseMenu = runner.find_child("PauseMenu") as PauseMenu
	# An array so the lambda can change the counter by reference.
	var quit_count: Array[int] = [0]
	run.quit_to_menu_requested.connect(func() -> void: quit_count[0] += 1)
	var cards: CardSelectionScreen = runner.find_child("CardSelectionScreen") as CardSelectionScreen
	cards.card_buttons()[0].pressed.emit()
	await await_millis(100)
	run.current_night().order.deliver(MACKEREL, DELIVERED_FISH)

	# With the tree paused, gdUnit4's timers stop: Esc goes straight to Input and the wait
	# is by frames, which go on with the game paused.
	var escape: InputEventAction = InputEventAction.new()
	escape.action = &"pause"
	escape.pressed = true
	Input.parse_input_event(escape)
	await run.get_tree().process_frame
	await run.get_tree().process_frame

	assert_bool(run.get_tree().paused).is_true()
	assert_bool(pause_menu.visible).is_true()

	(pause_menu.find_child("QuitButton") as Button).pressed.emit()

	assert_bool(run.get_tree().paused).is_false()
	assert_int(quit_count[0]).is_equal(1)
	assert_int(MetaProgress.state.points).is_equal(DELIVERED_FISH)
