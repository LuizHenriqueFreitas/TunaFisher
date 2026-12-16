class_name RunOverScreen
extends CanvasLayer
## Run over screen: the reason (deal off or death), the clients' final line, how many
## nights the player survived, the points earned and the new run and main menu buttons.
## Built with Godot's built-in components: function before design.

signal new_run_requested
signal main_menu_requested

@onready var _title: Label = %Title
@onready var _message: Label = %Message
@onready var _nights: Label = %Nights
@onready var _points: Label = %Points
@onready var _new_run_button: Button = %NewRunButton
@onready var _main_menu_button: Button = %MainMenuButton


## Starts hidden and connects the buttons to the signals.
func _ready() -> void:
	hide()
	_new_run_button.pressed.connect(new_run_requested.emit)
	_main_menu_button.pressed.connect(main_menu_requested.emit)


## Shows the reason for the end, the final line, the nights lived and the points earned.
func show_summary(title: String, message: String, nights_survived: int, points: int) -> void:
	_title.text = title
	_message.text = message
	_nights.text = _nights_text(nights_survived)
	_points.text = "Points earned: %d" % points
	show()
	_new_run_button.grab_focus()


## Returns the sentence with the nights survived, in the singular for one night.
func _nights_text(nights_survived: int) -> String:
	if nights_survived <= 0:
		return "You didn't survive a single night."
	if nights_survived == 1:
		return "You lasted 1 night."
	return "You lasted %d nights." % nights_survived
