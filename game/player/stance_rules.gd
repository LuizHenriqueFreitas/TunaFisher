class_name StanceRules
extends RefCounted
## Pure rules of the player's stance: walking, sprinting or crouched.

enum Stance { STANDING, SPRINTING, CROUCHING }


## Decides the frame's stance. In the air, the stance does not change; on the ground, crouch beats
## sprint, crouched only stands up with free room above, and sprinting requires standing and walking
## forward.
static func resolve(
	current: Stance,
	wants_sprint: bool,
	wants_crouch: bool,
	moving_forward: bool,
	can_stand: bool,
	on_floor: bool = true,
) -> Stance:
	# Crouching in the air shrinks the capsule from top to bottom and the camera plummets, as if the
	# player fell. Whoever holds crouch in the air crouches on landing.
	if not on_floor:
		return current
	if wants_crouch:
		return Stance.CROUCHING
	if current == Stance.CROUCHING and not can_stand:
		return Stance.CROUCHING
	if wants_sprint and moving_forward:
		return Stance.SPRINTING
	return Stance.STANDING


## Walking speed multiplier in the stance.
static func speed_multiplier(
	stance: Stance, sprint_multiplier: float, crouch_multiplier: float
) -> float:
	match stance:
		Stance.SPRINTING:
			return sprint_multiplier
		Stance.CROUCHING:
			return crouch_multiplier
	return 1.0


## Capsule height the stance asks for.
static func target_height(stance: Stance, stand_height: float, crouch_height: float) -> float:
	return crouch_height if stance == Stance.CROUCHING else stand_height


## Brings the current height closer to the requested height, without overshooting it.
static func next_height(current: float, target: float, speed: float, delta: float) -> float:
	return move_toward(current, target, speed * delta)
