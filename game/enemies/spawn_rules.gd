class_name SpawnRules
extends RefCounted
## Pure rules of the darkness enemies' spawning.

## Interval returned when the light is at the threshold or above: nobody climbs aboard.
const NO_SPAWN: float = -1.0


## Darkness from 0 (light at the threshold or above) to 1 (no light at all).
static func darkness(light_level: float, threshold: float) -> float:
	if threshold <= 0.0 or light_level >= threshold:
		return 0.0
	return clampf((threshold - light_level) / threshold, 0.0, 1.0)


## Seconds between one spawn and the next: the maximum just below the threshold, dropping to the
## minimum in total darkness. [constant NO_SPAWN] with the light at the threshold or above.
static func spawn_interval(
	light_level: float, threshold: float, min_seconds: float, max_seconds: float
) -> float:
	if light_level >= threshold:
		return NO_SPAWN
	return lerpf(max_seconds, min_seconds, darkness(light_level, threshold))
