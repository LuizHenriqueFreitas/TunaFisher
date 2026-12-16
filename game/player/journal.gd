class_name Journal
extends Node3D
## Journal the player holds with both hands. It is tied to the Head's horizontal turn, and
## not to the camera's tilt, so it only shows when the player looks down.
## The Hands decide when to open and close it.

## How far the journal drops, in meters, when put away.
@export var stow_drop: float = 0.4
@export var move_seconds: float = 0.2

var is_open: bool = false

var _held_position: Vector3
var _night_number: int = 0
var _order: NightOrder
var _tween: Tween

@onready var _text: Label3D = $Page/Text


## Keeps the reading position and starts with the journal put away and hidden.
func _ready() -> void:
	_held_position = position
	position = _stowed_position()
	visible = false


## Starts showing this night and this order, rewriting the text on each delivery.
func display(night_number: int, order: NightOrder) -> void:
	if _order != null and _order.changed.is_connected(_refresh):
		_order.changed.disconnect(_refresh)
	_night_number = night_number
	_order = order
	_order.changed.connect(_refresh)
	_refresh()


## Shows the journal and raises it to the reading position; does nothing if it is already open.
func open() -> void:
	if is_open:
		return
	is_open = true
	visible = true
	_restart_tween().tween_property(self, "position", _held_position, move_seconds)


## Lowers the journal and hides it at the end of the movement.
func close() -> void:
	if not is_open:
		return
	is_open = false
	var tween: Tween = _restart_tween()
	tween.tween_property(self, "position", _stowed_position(), move_seconds)
	tween.tween_callback(hide)


## Cancels the movement in progress and returns a new Tween.
func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween


## Rewrites the page's text with the current night and order.
func _refresh() -> void:
	_text.text = JournalText.compose(_night_number, _order)


## Returns the position of the put-away journal: the reading one lowered by stow_drop.
func _stowed_position() -> Vector3:
	return _held_position + Vector3.DOWN * stow_drop
