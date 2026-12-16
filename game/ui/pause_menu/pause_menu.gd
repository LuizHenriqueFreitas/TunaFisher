class_name PauseMenu
extends CanvasLayer
## Pause menu: resume or quit to the main menu (counts as a defeat, and the run's points are paid).
## It keeps processing with the game paused, which is why it is the one listening to Esc; the Run
## decides whether the pause may open.

signal toggle_requested
signal resume_requested
signal quit_requested

@onready var _resume_button: Button = %ResumeButton
@onready var _quit_button: Button = %QuitButton


## Starts hidden and connects the buttons to the signals.
func _ready() -> void:
	hide()
	_resume_button.pressed.connect(resume_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)


## Emits toggle_requested on pressing the pause action and marks the event as handled. Uses _input,
## and not _unhandled_input, because the Run's SubViewportContainer consumes the events before the
## "unhandled" phase.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		toggle_requested.emit()
		get_viewport().set_input_as_handled()


## Shows the menu and gives focus to the resume button.
func open() -> void:
	show()
	_resume_button.grab_focus()


## Hides the menu.
func close() -> void:
	hide()
