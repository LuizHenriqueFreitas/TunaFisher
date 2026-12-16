class_name MovementRules
extends RefCounted
## Pure rules of first-person movement, in the Source engine's model (Half-Life 2): friction
## on the ground, acceleration proportional to the desired speed and almost no control in the air
## (decision 0028). The vertical component (gravity) stays with the caller.

## Speed, in m/s, below which the direction is treated as stopped.
const STOPPED_SPEED: float = 0.0001


## Horizontal velocity of the next frame on the ground: applies the friction and then accelerates in
## the input's direction up to [param max_speed]. [param wish_direction] is the input's direction in
## the world; its length is limited to 1.
static func ground_velocity(
	current: Vector3,
	wish_direction: Vector3,
	max_speed: float,
	acceleration: float,
	friction: float,
	stop_speed: float,
	delta: float,
) -> Vector3:
	var slowed: Vector3 = apply_friction(current, friction, stop_speed, delta)
	return accelerate(slowed, wish_direction, max_speed, acceleration, delta)


## Horizontal velocity of the next frame in the air: no friction, and the input only takes the
## velocity in its own direction up to [param speed_cap]. Brakes opposite momentum, but gains no new
## speed.
static func air_velocity(
	current: Vector3,
	wish_direction: Vector3,
	max_speed: float,
	acceleration: float,
	speed_cap: float,
	delta: float,
) -> Vector3:
	return accelerate(current, wish_direction, max_speed, acceleration, delta, speed_cap)


## Brakes the horizontal velocity by friction: loses [param friction] × the speed per second, but
## never less than [param friction] × [param stop_speed], so the end of the braking is linear and
## the player stops for good instead of sliding forever.
static func apply_friction(
	current: Vector3, friction: float, stop_speed: float, delta: float
) -> Vector3:
	var flat: Vector3 = Vector3(current.x, 0.0, current.z)
	var speed: float = flat.length()
	if speed < STOPPED_SPEED:
		return Vector3.ZERO
	var drop: float = maxf(speed, stop_speed) * friction * delta
	return flat * (maxf(speed - drop, 0.0) / speed)


## Accelerates the horizontal velocity in the input's direction: adds up to [param acceleration] ×
## the desired speed per second, without exceeding the desired speed in that direction. The desired
## speed is [param max_speed] × the input's length, limited to [param speed_cap] only in how much is
## left to add (Source's air rule).
static func accelerate(
	current: Vector3,
	wish_direction: Vector3,
	max_speed: float,
	acceleration: float,
	delta: float,
	speed_cap: float = INF,
) -> Vector3:
	var flat: Vector3 = Vector3(current.x, 0.0, current.z)
	var flat_wish: Vector3 = Vector3(wish_direction.x, 0.0, wish_direction.z).limit_length(1.0)
	if flat_wish.length() < STOPPED_SPEED:
		return flat
	var direction: Vector3 = flat_wish.normalized()
	var wish_speed: float = max_speed * flat_wish.length()
	var missing: float = minf(wish_speed, speed_cap) - flat.dot(direction)
	if missing <= 0.0:
		return flat
	return flat + direction * minf(acceleration * wish_speed * delta, missing)


## Vertical exit speed of the jump to rise [param height] meters with [param gravity].
static func jump_speed(gravity: float, height: float) -> float:
	return sqrt(2.0 * maxf(gravity, 0.0) * maxf(height, 0.0))
