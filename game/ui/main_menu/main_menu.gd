class_name MainMenu
extends CanvasLayer
## Main menu: new run, upgrades and quit, with the saved points. The title is the project's
## name. Built with Godot's built-in components: function before design.

signal new_run_requested
signal upgrades_requested
signal quit_requested

@onready var _title: Label = %Title
@onready var _points: Label = %Points
@onready var _new_run_button: Button = %NewRunButton
@onready var _upgrades_button: Button = %UpgradesButton
@onready var _quit_button: Button = %QuitButton


## Writes the project's name in the title and connects the buttons to the signals.
func _ready() -> void:
	_title.text = str(ProjectSettings.get_setting("application/config/name"))
	_new_run_button.pressed.connect(new_run_requested.emit)
	_upgrades_button.pressed.connect(upgrades_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)


## Shows the menu with the current points.
func open() -> void:
	_points.text = "Points: %d" % MetaProgress.state.points
	show()
	_new_run_button.grab_focus()
