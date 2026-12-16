class_name TableNote
extends Interactable
## The clients' note on the cabin table. The colored pin shows from afar how the previous night
## went; the text is read on the HUD, by pressing E.

const PIN_COLORS: Dictionary[RunRules.Pin, Color] = {
	RunRules.Pin.BLUE: Color(0.2, 0.45, 1.0),
	RunRules.Pin.YELLOW: Color(1.0, 0.8, 0.1),
	RunRules.Pin.RED: Color(1.0, 0.15, 0.1),
}
const PIN_MARKS: Dictionary[RunRules.Pin, String] = {
	RunRules.Pin.BLUE: "",
	RunRules.Pin.YELLOW: "!",
	RunRules.Pin.RED: "!!",
}

@export var hud_events: HudEvents

var _text: String = ""
var _reading: bool = false

@onready var _pin: MeshInstance3D = $Pin
@onready var _mark: Label3D = $Mark


## Warns if HudEvents is missing and starts with no note on the table.
func _ready() -> void:
	if hud_events == null:
		push_warning("TableNote without HudEvents: the note cannot be read.")
	visible = false


## Puts the note on the table. An empty text leaves the table without a note.
func show_note(text: String, pin: RunRules.Pin) -> void:
	_text = text
	visible = not text.is_empty()
	# Unshaded, so the pin draws attention even in low light.
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = PIN_COLORS[pin]
	_pin.material_override = material
	_mark.text = PIN_MARKS[pin]
	_mark.modulate = PIN_COLORS[pin]


## Returns the interaction hint (read or put down the note); empty if there is no note or HudEvents.
func get_prompt(_hands: Hands) -> String:
	if _text.is_empty() or hud_events == null:
		return ""
	return "Put down note" if _reading else "Read note"


## Opens the note's reading on the HUD or, if it is already open, closes it.
func interact(_hands: Hands) -> void:
	if _reading:
		_close()
	else:
		_reading = true
		hud_events.note_opened.emit(_text)


## Closes the reading when the crosshair leaves the note.
func focus_exited() -> void:
	if _reading:
		_close()


## Closes the note's reading on the HUD.
func _close() -> void:
	_reading = false
	hud_events.note_closed.emit()
