class_name MouseLook
extends Node3D
## First-person look: turns this node horizontally and the child camera vertically.
## It only reacts with the mouse captured, so the free cursor does not move the camera.

## Degrees turned per pixel of mouse motion on the screen.
@export var sensitivity_degrees: float = 0.15
@export var max_pitch_degrees: float = 85.0

## True while the camera turns on its own to a point; the mouse is ignored until it ends.
var _turning: bool = false

## Camera tilt requested by the sway compensation, in this node's frame. The camera
## keeps this tilt multiplied by the gaze.
var _view_tilt: Basis = Basis.IDENTITY

@onready var _camera: Camera3D = $Camera3D


## Turns this node (the Head) horizontally and the child camera vertically, with the pitch limited
## to ±max_pitch_degrees; only acts with the mouse captured and outside turn_towards' automatic
## turn.
func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or _turning:
		return
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion == null:
		return
	# screen_relative does not depend on the scale of the low-resolution SubViewport (decision
	# 0009).
	var turn_degrees: Vector2 = motion.screen_relative * sensitivity_degrees
	rotate_y(deg_to_rad(-turn_degrees.x))
	var max_pitch: float = deg_to_rad(max_pitch_degrees)
	# The vertical look is measured without the sway's tilt, which is reapplied on top.
	var look_basis: Basis = _view_tilt.inverse() * _camera.basis
	var pitch: float = clampf(
		look_basis.get_euler().x - deg_to_rad(turn_degrees.y), -max_pitch, max_pitch
	)
	_camera.basis = _view_tilt * Basis(Vector3.RIGHT, pitch)


## Turns smoothly, over [param seconds], until looking at [param point] (in the world). During the
## turn the mouse is ignored; afterwards, the look is free again.
func turn_towards(point: Vector3, seconds: float = 0.5) -> void:
	var parent: Node3D = get_parent() as Node3D
	var direction: Vector3 = parent.global_basis.inverse() * (point - _camera.global_position)
	if direction.is_zero_approx():
		return
	var start_yaw: float = rotation.y
	var start_pitch: float = (_view_tilt.inverse() * _camera.basis).get_euler().x
	var target_yaw: float = atan2(-direction.x, -direction.z)
	var max_pitch: float = deg_to_rad(max_pitch_degrees)
	var target_pitch: float = clampf(
		atan2(direction.y, Vector2(direction.x, direction.z).length()), -max_pitch, max_pitch
	)
	_turning = true
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(
		_apply_turn.bind(start_yaw, start_pitch, target_yaw, target_pitch), 0.0, 1.0, seconds
	)
	tween.finished.connect(func() -> void: _turning = false)


## Swaps the camera's extra tilt (the sway compensation, in this node's frame) for the new one,
## without undoing the rest of its orientation.
func set_view_tilt(tilt: Basis) -> void:
	# orthonormalized keeps the rounding error of one swap per frame from turning into scale.
	_camera.basis = (tilt * _view_tilt.inverse() * _camera.basis).orthonormalized()
	_view_tilt = tilt


## Step of the automatic turn: [param progress] goes from 0 to 1 between the start and target
## orientations.
func _apply_turn(
	progress: float, start_yaw: float, start_pitch: float, target_yaw: float, target_pitch: float
) -> void:
	rotation.y = lerp_angle(start_yaw, target_yaw, progress)
	_camera.basis = _view_tilt * Basis(Vector3.RIGHT, lerpf(start_pitch, target_pitch, progress))
