extends GdUnitTestSuite
## Main behavior of drowning: falling into the sea kills the player and ends the run.

const RUN_SCENE: String = "res://run/run.tscn"
const SHORT_TRANSITION_SECONDS: float = 0.05
## The test's own save, so it does not touch the player's progress.
const TEST_SAVE_PATH: String = "user://test_drowning_meta.cfg"
## A point outside the hull, well below the sea's surface.
const SEA_POINT: Vector3 = Vector3(12.0, -3.0, 0.0)


func before_test() -> void:
	MetaProgress.use_save_path(TEST_SAVE_PATH)


func after_test() -> void:
	MetaProgress.use_save_path(MetaProgress.DEFAULT_SAVE_PATH)
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(TEST_SAVE_PATH)


func test_falling_into_the_sea_kills_the_player() -> void:
	var runner: GdUnitSceneRunner = scene_runner(RUN_SCENE)
	var run: Run = runner.scene() as Run
	var overlay: TransitionOverlay = runner.find_child("TransitionOverlay") as TransitionOverlay
	overlay.cover_seconds = SHORT_TRANSITION_SECONDS
	var cards: CardSelectionScreen = runner.find_child("CardSelectionScreen") as CardSelectionScreen
	cards.card_buttons()[0].pressed.emit()
	await await_millis(100)
	var player: Player = run.current_night().find_child("Player") as Player
	assert_bool(player.health.is_dead()).is_false()

	player.global_position = SEA_POINT
	await await_millis(300)

	assert_bool(player.health.is_dead()).is_true()
	assert_bool(run.state.died).is_true()
