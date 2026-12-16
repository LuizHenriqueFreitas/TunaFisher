class_name HookRules
extends RefCounted
## Pure rules of the hook's physics: air drag, the water's buoyancy and drag, settling and the
## line's limit. The hook is treated as a sphere (the bobber) of radius [param radius] and mass
## [param mass]. FishingHook is the one that applies the result to the body.

## Density of sea water and of air, in kg/m³.
const WATER_DENSITY: float = 1025.0
const AIR_DENSITY: float = 1.2
## Drag coefficient of a sphere.
const SPHERE_DRAG_COEFFICIENT: float = 0.47


## How much of the sphere is below the surface: the height of the submerged cap, from 0 (out of the
## water) to 2 × radius (fully sunk). [param surface_y] is the water's height and [param center_y]
## that of the sphere's center.
static func immersion(surface_y: float, center_y: float, radius: float) -> float:
	return clampf(surface_y - (center_y - radius), 0.0, 2.0 * radius)


## Volume of the submerged cap, in m³: π·h²·(3r − h)/3. With h = 2r it gives the whole sphere's
## volume.
static func submerged_volume(immersion_height: float, radius: float) -> float:
	var h: float = clampf(immersion_height, 0.0, 2.0 * radius)
	return PI * h * h * (3.0 * radius - h) / 3.0


## Area, in m², that the submerged part shows to someone looking from the side (horizontal drag):
## the circular segment of the sphere cut by the surface.
static func lateral_area(immersion_height: float, radius: float) -> float:
	var h: float = clampf(immersion_height, 0.0, 2.0 * radius)
	if h <= 0.0:
		return 0.0
	var chord: float = sqrt(maxf(2.0 * radius * h - h * h, 0.0))
	return radius * radius * acos((radius - h) / radius) - (radius - h) * chord


## Area, in m², that the submerged part shows to someone looking from above or below (vertical
## drag): the waterline circle, which becomes the sphere's whole section past the equator.
static func vertical_area(immersion_height: float, radius: float) -> float:
	var h: float = clampf(immersion_height, 0.0, 2.0 * radius)
	if h >= radius:
		return PI * radius * radius
	return PI * (2.0 * radius * h - h * h)


## Upward acceleration of the buoyancy (Archimedes' principle): weight of the displaced volume of
## water, divided by the mass.
static func buoyancy_acceleration(
	immersion_height: float, radius: float, mass: float, gravity: float
) -> float:
	return WATER_DENSITY * submerged_volume(immersion_height, radius) * gravity / mass


## Coefficient of the quadratic drag, in 1/m: ½·ρ·Cd·A / m. The drag acceleration is this value
## times |v|·v, against the velocity.
static func drag_coefficient(density: float, area: float, mass: float) -> float:
	return 0.5 * density * SPHERE_DRAG_COEFFICIENT * area / mass


## Acceleration of the quadratic drag on [param velocity], integrated implicitly:
## the step's velocity is v / (1 + c·|v|·dt), so the drag never reverses the motion, however strong
## it is (in the water the coefficient reaches dozens of 1/m). [param horizontal_coefficient]
## acts on x and z; [param vertical_coefficient], on y.
static func drag_acceleration(
	velocity: Vector3, horizontal_coefficient: float, vertical_coefficient: float, delta: float
) -> Vector3:
	var speed: float = velocity.length()
	var horizontal_factor: float = 1.0 / (1.0 + horizontal_coefficient * speed * delta)
	var vertical_factor: float = 1.0 / (1.0 + vertical_coefficient * speed * delta)
	var slowed: Vector3 = Vector3(
		velocity.x * horizontal_factor, velocity.y * vertical_factor, velocity.z * horizontal_factor
	)
	return (slowed - velocity) / delta


## Acceleration of the air drag on the whole sphere.
static func air_acceleration(
	velocity: Vector3, radius: float, mass: float, delta: float
) -> Vector3:
	var coefficient: float = drag_coefficient(AIR_DENSITY, PI * radius * radius, mass)
	return drag_acceleration(velocity, coefficient, coefficient, delta)


## Extra acceleration of a hook with [param immersion_height] of the sphere in the water, added to
## the engine's gravity: buoyancy upward, the water's drag and the tug of [param pull_force] (N)
## downward, which is the fish's bite. Out of the water (height 0), it is zero.
static func water_acceleration(
	immersion_height: float,
	velocity: Vector3,
	radius: float,
	mass: float,
	gravity: float,
	pull_force: float,
	delta: float,
) -> Vector3:
	if immersion_height <= 0.0:
		return Vector3.ZERO
	var horizontal: float = drag_coefficient(
		WATER_DENSITY, lateral_area(immersion_height, radius), mass
	)
	var vertical: float = drag_coefficient(
		WATER_DENSITY, vertical_area(immersion_height, radius), mass
	)
	var lift: Vector3 = Vector3(
		0.0, buoyancy_acceleration(immersion_height, radius, mass, gravity) - pull_force / mass, 0.0
	)
	return lift + drag_acceleration(velocity, horizontal, vertical, delta)


## Says whether the hook is still enough to count as settled: speed below
## [param max_speed].
static func is_resting(speed: float, max_speed: float) -> bool:
	return speed <= max_speed


## The hook's velocity with the line at its limit: removes the part that takes it away from the rod.
## Within the limit, changes nothing.
static func limit_velocity(
	position: Vector3, velocity: Vector3, anchor: Vector3, max_length: float
) -> Vector3:
	var offset: Vector3 = position - anchor
	var distance: float = offset.length()
	if distance < max_length or distance <= 0.0001:
		return velocity
	var outward: Vector3 = offset / distance
	var radial: float = velocity.dot(outward)
	if radial <= 0.0:
		return velocity
	return velocity - outward * radial


## Acceleration with which the line stretched past [param max_length] pulls the hook toward the rod,
## like a spring. With slack, it is zero.
static func pull_acceleration(
	position: Vector3, anchor: Vector3, max_length: float, stiffness: float
) -> Vector3:
	var offset: Vector3 = anchor - position
	var distance: float = offset.length()
	var excess: float = distance - max_length
	if excess <= 0.0 or distance <= 0.0001:
		return Vector3.ZERO
	return offset / distance * stiffness * excess
