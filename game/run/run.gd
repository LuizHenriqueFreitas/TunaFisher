class_name Run
extends Node
## A run: offers cards before the first night and between nights, creates each night, evaluates the
## order at dawn and ends the run on the third failure or with the player's death. The rules
## live in RunState, RunRules and CardRules (decision 0013).

signal run_over
signal new_run_requested
signal main_menu_requested
## The player left through the pause menu: the points have already been paid and Main goes back to
## the menu.
signal quit_to_menu_requested
## A menu (card selection or pause) opened or closed: Main frees or recaptures the mouse.
signal menu_opened
signal menu_closed

const DEAL_BROKEN_TITLE: String = "THE DEAL IS OFF"
const DEATH_TITLE: String = "YOU DIED"

@export var night_scene: PackedScene
@export var note_lines: NoteLines
@export var card_pool: CardPool
## Time held on the dawn screen before moving on, in seconds.
@export var dawn_hold_seconds: float = 3.0

var state: RunState = RunState.new()

var _night: Night
var _selection: Array[CardData] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## The run's points are paid only once, at the end (deal off, death or quitting).
var _points_paid: bool = false

@onready var _hud: Hud = $Hud
@onready var _night_viewport: SubViewport = $LowResView/SubViewport
@onready var _transition: TransitionOverlay = $TransitionOverlay
@onready var _card_screen: CardSelectionScreen = $CardSelectionScreen
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _run_over_screen: RunOverScreen = $RunOverScreen


## Draws the seed, builds the card pool, connects the screens' signals and opens the first card
## selection.
func _ready() -> void:
	_rng.randomize()
	state.start_card_pool(card_pool.cards)
	_run_over_screen.new_run_requested.connect(new_run_requested.emit)
	_run_over_screen.main_menu_requested.connect(main_menu_requested.emit)
	_card_screen.card_chosen.connect(_on_card_screen_card_chosen)
	_card_screen.card_replaced.connect(_on_card_screen_card_replaced)
	_card_screen.refused.connect(_close_cards)
	_card_screen.reroll_requested.connect(_on_card_screen_reroll_requested)
	_pause_menu.toggle_requested.connect(_on_pause_menu_toggle_requested)
	_pause_menu.resume_requested.connect(_resume)
	_pause_menu.quit_requested.connect(_on_pause_menu_quit_requested)
	_hud.hide()
	_offer_cards()


## Night in progress, or null between nights.
func current_night() -> Night:
	return _night


## The pause only opens with a night in progress: on the card selection, at dawn and on run over,
## pausing would lock the transitions the Run awaits.
func can_pause() -> bool:
	return _night != null and not _night.is_ended() and not _card_screen.visible


## Pauses the game and opens the pause menu.
func _pause() -> void:
	get_tree().paused = true
	_pause_menu.open()
	menu_opened.emit()


## Resumes the game and closes the pause menu.
func _resume() -> void:
	get_tree().paused = false
	_pause_menu.close()
	menu_closed.emit()


## Esc: resumes if paused; otherwise pauses, if pausing is allowed now.
func _on_pause_menu_toggle_requested() -> void:
	if get_tree().paused:
		_resume()
	elif can_pause():
		_pause()


## Quitting counts as a defeat: the fish already delivered count, and the points are paid.
func _on_pause_menu_quit_requested() -> void:
	get_tree().paused = false
	_pause_menu.close()
	state.add_delivered_fish(_night.order.delivered_total())
	_pay_points()
	quit_to_menu_requested.emit()


## Shows the card selection; with the pool empty, skips straight to the night.
func _offer_cards() -> void:
	_selection = CardRules.draw_selection(
		state.card_pool,
		card_pool.selection_size,
		card_pool.common_chance,
		card_pool.rare_chance,
		_rng
	)
	if _selection.is_empty():
		_start_night()
		return
	_card_screen.show_selection(_selection, state.equipped, state.rerolls_left, state.slots_full())
	menu_opened.emit()


## Closes the card selection and starts the night.
func _close_cards() -> void:
	_card_screen.close()
	menu_closed.emit()
	_start_night()


## Creates the night with the note, the bonuses and the night's number, puts it in the tree and
## shows the entry transition.
func _start_night() -> void:
	var kind: RunRules.NoteKind = RunRules.note_kind(state.last_outcome, state.failures)
	_night = night_scene.instantiate() as Night
	_night.night_number = state.night_number
	_night.table_note_text = note_lines.text_for(kind)
	_night.table_note_pin = RunRules.pin_for(kind)
	_night.player_stats = state.player_stats(MetaProgress.upgrade_percents())
	_night.night_finished.connect(_on_night_night_finished)
	_night.player_died.connect(_on_night_player_died)
	_night_viewport.add_child(_night)
	_hud.reset()
	_transition.reveal("NIGHT %d" % state.night_number)


## Equips the chosen card and starts the night.
func _on_card_screen_card_chosen(card: CardData) -> void:
	state.choose(card)
	_close_cards()


## Swaps the equipped card for the chosen one and starts the night.
func _on_card_screen_card_replaced(old_card: CardData, new_card: CardData) -> void:
	state.replace(old_card, new_card)
	_close_cards()


## Spends a reroll, if any, and draws a new selection.
func _on_card_screen_reroll_requested() -> void:
	if not state.use_reroll():
		return
	_card_screen.close()
	_offer_cards()


## At dawn, records the delivered fish and evaluates the order: ends the run on the third failure;
## otherwise, covers the screen and offers the next night's cards.
func _on_night_night_finished(order: NightOrder) -> void:
	_hud.hide()
	await _transition.play_dawn()
	await get_tree().create_timer(dawn_hold_seconds).timeout
	state.add_delivered_fish(order.delivered_total())
	state.finish_night(order.missing_total())
	if state.is_over():
		_show_run_over(DEAL_BROKEN_TITLE, note_lines.run_over)
		return
	await _transition.cover()
	# The old night leaves at the end of the frame; the selection and the next night come in under
	# the black screen.
	_night.queue_free()
	_night = null
	_offer_cards()


## With the player's death, records the delivered fish, ends the run and shows the end screen.
func _on_night_player_died() -> void:
	_hud.hide()
	state.add_delivered_fish(_night.order.delivered_total())
	state.die()
	await _transition.cover()
	_show_run_over(DEATH_TITLE, note_lines.death)


## Shows the run over screen with the nights lived and the points paid, and announces it through the
## run_over signal.
func _show_run_over(title: String, message: String) -> void:
	var nights: int = RunRules.nights_survived(state.night_number, state.died)
	_run_over_screen.show_summary(title, message, nights, _pay_points())
	run_over.emit()


## Pays the run's points into MetaProgress, only once. Returns how much was paid.
func _pay_points() -> int:
	if _points_paid:
		return 0
	_points_paid = true
	var points: int = state.points()
	MetaProgress.add_points(points)
	return points
