class_name CastRules
extends RefCounted
## Pure rules of the cast: from the player's power to the hook's speed and, then, from the distance
## reached to the wait for the bite.


## The hook's initial speed: goes from [param min_speed] (power 0) to [param max_speed] (power 1).
static func launch_speed(power: float, min_speed: float, max_speed: float) -> float:
	return lerpf(min_speed, max_speed, clampf(power, 0.0, 1.0))


## The hook's initial velocity. The direction is the horizontal of [param facing] raised by
## [param angle_degrees]; looking up or down does not change the arc, only the power.
static func launch_velocity(
	facing: Vector3, power: float, min_speed: float, max_speed: float, angle_degrees: float
) -> Vector3:
	var flat: Vector3 = Vector3(facing.x, 0.0, facing.z)
	if flat.is_zero_approx():
		flat = Vector3.FORWARD
	flat = flat.normalized()
	var axis: Vector3 = flat.cross(Vector3.UP).normalized()
	var direction: Vector3 = flat.rotated(axis, deg_to_rad(angle_degrees))
	return direction * launch_speed(power, min_speed, max_speed)


## Point the hook leaves from. With no obstacle between the eye and the rod's tip ([param blocked]
## false), it is [param tip]; with one, it pulls back to [param margin] meters before the point
## [param hit] where the path from the eye to the tip hits, so the hook is never born inside a wall
## or on its other side. It never ends up behind the eye.
static func release_point(
	eye: Vector3, tip: Vector3, blocked: bool, hit: Vector3, margin: float
) -> Vector3:
	if not blocked or eye.is_equal_approx(tip):
		return tip
	var direction: Vector3 = eye.direction_to(tip)
	return eye + direction * maxf(eye.distance_to(hit) - margin, 0.0)


## Multiplier of the wait for the bite, 1 / (1 + d / d½): 1 with the hook at the feet and half at
## the distance [param half_distance]. There is no maximum range; the farther the water where the
## hook lands, the faster the fish bites, down to the floor [param minimum] (the bite is never
## instant).
static func bite_delay_multiplier(distance: float, half_distance: float, minimum: float) -> float:
	if half_distance <= 0.0:
		return clampf(minimum, 0.0, 1.0)
	return maxf(1.0 / (1.0 + maxf(distance, 0.0) / half_distance), minimum)
