class_name TransitionOverlay
extends CanvasLayer
## The run's screen transitions: the dawn notice, the black screen between nights and the title
## of the night that starts. Each transition can be awaited with await; starting a new one
## interrupts the previous one, so two do not fight over the same shade.

const DAWN_TEXT: String = "6:00 AM\nThe night is over."

## Opacity of the shade at dawn: the frozen scene stays visible underneath.
@export var dawn_shade_alpha: float = 0.85
@export var dawn_fade_seconds: float = 2.0
@export var message_fade_seconds: float = 1.0
@export var cover_seconds: float = 1.0
@export var title_hold_seconds: float = 1.5
@export var reveal_seconds: float = 1.5

var _tween: Tween

@onready var _shade: ColorRect = $Shade
@onready var _message: Label = $Message


## Darkens the screen over the frozen night and shows the dawn notice.
func play_dawn() -> void:
	_message.text = DAWN_TEXT
	var tween: Tween = _restart_tween()
	tween.tween_property(_shade, "color:a", dawn_shade_alpha, dawn_fade_seconds)
	tween.tween_property(_message, "modulate:a", 1.0, message_fade_seconds)
	await tween.finished


## Covers the screen in black, so the night swap happens unseen.
func cover() -> void:
	var tween: Tween = _restart_tween().set_parallel()
	tween.tween_property(_shade, "color:a", 1.0, cover_seconds)
	tween.tween_property(_message, "modulate:a", 0.0, cover_seconds)
	await tween.finished


## Shows the title over the black screen and then reveals the scene.
func reveal(title: String) -> void:
	_shade.color.a = 1.0
	_message.text = title
	_message.modulate.a = 1.0
	var tween: Tween = _restart_tween()
	tween.tween_interval(title_hold_seconds)
	tween.tween_property(_shade, "color:a", 0.0, reveal_seconds)
	tween.parallel().tween_property(_message, "modulate:a", 0.0, reveal_seconds)
	await tween.finished


## Kills the transition in progress and returns a new Tween; the killed tween does not emit
## finished.
func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween
