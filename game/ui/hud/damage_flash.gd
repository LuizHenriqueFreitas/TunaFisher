class_name DamageFlash
extends ColorRect
## A red flash over the whole screen when the player takes damage.

## Opacity at the flash's peak.
@export var peak_alpha: float = 0.35
@export var fade_seconds: float = 0.4

var _tween: Tween


## Starts transparent.
func _ready() -> void:
	color.a = 0.0


## Lights the flash at the peak and fades it out gradually.
func flash() -> void:
	if _tween != null:
		_tween.kill()
	color.a = peak_alpha
	_tween = create_tween()
	_tween.tween_property(self, "color:a", 0.0, fade_seconds)


## Turns the flash off at once.
func clear() -> void:
	if _tween != null:
		_tween.kill()
	color.a = 0.0
