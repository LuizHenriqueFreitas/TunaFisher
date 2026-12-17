class_name PlayerStance
extends Node
## The player's stance: standing, sprinting or crouching. Decides the stance with StanceRules and
## applies the height to the body's capsule and to the head (the eyes).

## Radius of the sphere that looks for a ceiling above the crouched head. Smaller than the capsule,
## so it does not lock the player needlessly next to a wall.
const CEILING_PROBE_RADIUS: float = 0.3

@export var stand_height: float = 1.8
@export var crouch_height: float = 1.1
## Distance from the eyes to the top of the capsule, in meters.
@export var eye_drop: float = 0.2
@export var sprint_multiplier: float = 1.6
@export var crouch_multiplier: float = 0.5
## Meters per second at which the capsule's height changes when crouching and standing up.
@export var height_change_speed: float = 4.0
@export var head: Node3D
@export var body_shape: CollisionShape3D
@export var ceiling_check: ShapeCast3D

var stance: StanceRules.Stance = StanceRules.Stance.STANDING

var _height: float
var _capsule: CapsuleShape3D


## Separates the capsule from the scene's other instances, builds the ceiling probe and applies the
## standing height.
func _ready() -> void:
	_height = stand_height
	# The sub-resource is shared between the scene's instances: without the copy, one night's player
	# would leave the capsule crouched for the next night's.
	_capsule = (body_shape.shape as CapsuleShape3D).duplicate() as CapsuleShape3D
	body_shape.shape = _capsule
	var probe: SphereShape3D = SphereShape3D.new()
	probe.radius = CEILING_PROBE_RADIUS
	ceiling_check.shape = probe
	ceiling_check.position = Vector3(0.0, crouch_height - CEILING_PROBE_RADIUS, 0.0)
	ceiling_check.target_position = Vector3(0.0, stand_height - crouch_height, 0.0)
	_apply_height()


## Updates the stance and the height every physics frame. [param moving_forward] says whether the
## input pushes the player forward; [param on_floor], whether they are on the ground (in the air the
## stance does not change).
func update(
	wants_sprint: bool, wants_crouch: bool, moving_forward: bool, on_floor: bool, delta: float
) -> void:
	stance = StanceRules.resolve(
		stance, wants_sprint, wants_crouch, moving_forward, _has_room_to_stand(), on_floor
	)
	var target: float = StanceRules.target_height(stance, stand_height, crouch_height)
	_height = StanceRules.next_height(_height, target, height_change_speed, delta)
	_apply_height()


## Walking speed multiplier in the current stance.
func speed_multiplier() -> float:
	return StanceRules.speed_multiplier(stance, sprint_multiplier, crouch_multiplier)


## Says whether standing fits: only queries the ceiling when crouched.
func _has_room_to_stand() -> bool:
	if stance != StanceRules.Stance.CROUCHING:
		return true
	ceiling_check.force_shapecast_update()
	return not ceiling_check.is_colliding()


## Puts the current height on the capsule (feet fixed on the ground) and on the eyes.
func _apply_height() -> void:
	_capsule.height = _height
	body_shape.position.y = _height / 2.0
	head.position.y = _height - eye_drop
