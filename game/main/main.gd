class_name Main
extends Node
## Root scene: opens on the main menu, switches between the menu, the upgrades screen and the run,
## and controls the mouse capture (free in any menu, captured during the night).

@export var run_scene: PackedScene

var _run: Run
## With a menu open, the click belongs to the menu and does not recapture the mouse.
var _menu_open: bool = false

@onready var _main_menu: MainMenu = $MainMenu
@onready var _upgrades_screen: UpgradesScreen = $UpgradesScreen


## Connects the buttons of the main menu and the upgrades screen and opens the main menu.
func _ready() -> void:
	_main_menu.new_run_requested.connect(_on_main_menu_new_run_requested)
	_main_menu.upgrades_requested.connect(_on_main_menu_upgrades_requested)
	_main_menu.quit_requested.connect(get_tree().quit)
	_upgrades_screen.back_requested.connect(_show_main_menu)
	_show_main_menu()


## If the mouse is free and no menu is open, a click outside the menus recaptures it (after
## switching windows, for example) and does not reach the game. Esc stays with the Run's pause menu.
## Uses _input, and not _unhandled_input, because the SubViewportContainer consumes the clicks
## before the "unhandled" phase.
func _input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if _menu_open or click == null or not click.pressed:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		# The click that recaptures the mouse must not become a game action (shot, fishing).
		get_viewport().set_input_as_handled()


## Shows the main menu, hiding the upgrades screen, and frees the mouse.
func _show_main_menu() -> void:
	_upgrades_screen.hide()
	_main_menu.open()
	_open_menu()


## Creates the Run, connects its signals and puts it in the tree with the mouse captured.
func _start_run() -> void:
	_main_menu.hide()
	_run = run_scene.instantiate() as Run
	_run.run_over.connect(_open_menu)
	_run.menu_opened.connect(_open_menu)
	_run.menu_closed.connect(_close_menu)
	_run.new_run_requested.connect(_on_run_new_run_requested)
	_run.main_menu_requested.connect(_on_run_main_menu_requested)
	_run.quit_to_menu_requested.connect(_on_run_main_menu_requested)
	# Before entering the tree: the Run may already open the card selection in its _ready.
	_close_menu()
	add_child(_run)


## Frees the current Run, if any.
func _end_run() -> void:
	if _run != null:
		_run.queue_free()
		_run = null


## Marks a menu as open and frees the mouse.
func _open_menu() -> void:
	_menu_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Marks the menus as closed and captures the mouse.
func _close_menu() -> void:
	_menu_open = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Starts a new run from the main menu.
func _on_main_menu_new_run_requested() -> void:
	_start_run()


## Swaps the main menu for the upgrades screen.
func _on_main_menu_upgrades_requested() -> void:
	_main_menu.hide()
	_upgrades_screen.open()


## Discards the current run and starts another.
func _on_run_new_run_requested() -> void:
	_end_run()
	_start_run()


## Discards the current run and goes back to the main menu.
func _on_run_main_menu_requested() -> void:
	_end_run()
	_show_main_menu()
