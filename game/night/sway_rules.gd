class_name SwayRules
extends RefCounted
## Pure rule of the boat's sway over time.


## Sway angles in radians: x = pitch (bow rises and falls), z = roll (side to side).
## Each axis is a sine wave with its own period, so the motion does not look mechanical.
## A zero or negative period leaves the axis still.
static func angles(
	time: float,
	pitch_amplitude: float,
	pitch_period: float,
	roll_amplitude: float,
	roll_period: float,
	intensity: float,
) -> Vector3:
	var pitch: float = _wave(time, pitch_amplitude * intensity, pitch_period)
	var roll: float = _wave(time, roll_amplitude * intensity, roll_period)
	return Vector3(pitch, 0.0, roll)


## Returns the sway's sine wave at the given instant; a zero or negative period returns zero.
static func _wave(time: float, amplitude: float, period: float) -> float:
	if period <= 0.0:
		return 0.0
	return amplitude * sin(TAU * time / period)


## Rotation, in the boat's frame, that the head makes to stay upright against the sway.
## The outside world turns -sway; the camera turns the fraction compensation (0 to 1) of that same
## angle, so the world appears turned by (1 - compensation) times the sway, and the boat's interior,
## attached to it, the opposite.
static func view_tilt(sway: Vector3, compensation: float) -> Basis:
	return Basis.from_euler(-sway * clampf(compensation, 0.0, 1.0))


## Converts a rotation given in the boat's frame to the frame of a node whose global basis is
## node_basis. It holds for any look direction: a roll sway becomes pitch for whoever
## looks to the side.
static func to_local(tilt: Basis, node_basis: Basis) -> Basis:
	var inverse: Basis = node_basis.orthonormalized().inverse()
	return inverse * tilt * node_basis.orthonormalized()
