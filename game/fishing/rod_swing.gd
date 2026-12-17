class_name RodSwing
extends Node
## The rod's gesture in the cast, visual only: raises the rod backwards, over the shoulder, while
## the player chooses the power, and swings it forward on casting. Announces when the rod stops in
## front, which is the instant the hook leaves the tip.

## The rod stopped in front at the end of the swing: it is time to release the hook.
signal released

## The rod's pivot, at the handle; the gesture turns it around its own X axis.
@export var grip: Node3D
## How much the rod turns backwards when raised, in degrees, from rest (which already has the tip
## 30° above the horizontal): 80° leaves the tip a little behind the vertical.
@export var raise_degrees: float = 80.0
## Duration of the raise, in seconds.
@export var raise_seconds: float = 0.25
## Duration of the forward swing, in seconds: the hook leaves this long after the click.
@export var swing_seconds: float = 0.18

var _rest_angle: float = 0.0
var _tween: Tween


## Keeps the rod's rest angle. Without a grip, logs a warning and the gesture does not work.
func _ready() -> void:
	if grip == null:
		push_warning("RodSwing without a grip: the rod does not move during the cast.")
		return
	_rest_angle = grip.rotation.x


## Raises the rod backwards, slowing down on reaching the top.
func raise() -> void:
	if grip == null:
		return
	var raised: float = _rest_angle + deg_to_rad(raise_degrees)
	var step: PropertyTweener = _start_tween().tween_property(
		grip, "rotation:x", raised, raise_seconds
	)
	step.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Swings the rod forward, accelerating to rest, and emits released when it stops. Without a
## grip, emits released at once, so the cast does not get stuck.
func swing() -> void:
	if grip == null:
		released.emit()
		return
	var tween: Tween = _start_tween()
	var step: PropertyTweener = tween.tween_property(grip, "rotation:x", _rest_angle, swing_seconds)
	step.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(released.emit)


## Puts the rod at rest at once and interrupts the gesture in progress, without emitting released.
func reset() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	if grip != null:
		grip.rotation.x = _rest_angle


## Interrupts the gesture in progress and returns a new tween for the next one.
func _start_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween
