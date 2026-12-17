class_name ViewStabilizer
extends Node
## Makes the player try to stay upright while the boat sways: the camera turns a fraction of the
## sway, so the horizon and the sky sway less on screen and the boat's interior sways a
## little. It does not touch the outside world: it keeps turning as a whole (BoatSway).

## Who applies the tilt to the camera. The player's Head.
@export var look: MouseLook
## Fraction of the sway the head compensates: 0 leaves the camera attached to the boat (the world
## sways fully) and 1 leaves the world still on screen (the boat's interior sways fully).
@export_range(0.0, 1.0, 0.01) var compensation: float = 0.5


## Receives the boat's sway (radians, x = pitch, z = roll) and tilts the camera to
## compensate it, in the viewer's frame. Linked to BoatSway.sway_changed by the Night.
func set_sway(angles: Vector3) -> void:
	var tilt: Basis = SwayRules.view_tilt(angles, compensation)
	look.set_view_tilt(SwayRules.to_local(tilt, look.global_basis))
