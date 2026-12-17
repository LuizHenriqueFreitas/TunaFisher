class_name LightingRules
extends RefCounted
## Pure rules of the boat's lighting: the light level and the failure draw.


## Light level from 0 to 1: the fraction of good bulbs with the generator running. Without the
## generator only the emergency light remains, which does not count.
static func light_level(good_bulbs: int, total_bulbs: int, powered: bool) -> float:
	if not powered or total_bulbs <= 0:
		return 0.0
	return clampf(float(good_bulbs) / float(total_bulbs), 0.0, 1.0)


## Chance of a failure happening in a step of [param delta] seconds, given the mean interval
## between failures. It does not depend on the frame rate: two 0.5 s steps equal one 1 s step.
## A zero or negative mean interval turns the failure off.
static func failure_chance(delta: float, mean_seconds: float) -> float:
	if delta <= 0.0 or mean_seconds <= 0.0:
		return 0.0
	return 1.0 - exp(-delta / mean_seconds)


## Mean interval between failures with the storm: at the peak ([param storm_strength] 1), the
## failures become [param multiplier] times more frequent. A turned-off interval stays off.
static func storm_mean(mean_seconds: float, storm_strength: float, multiplier: float) -> float:
	if mean_seconds <= 0.0:
		return mean_seconds
	var frequency: float = lerpf(1.0, maxf(multiplier, 1.0), clampf(storm_strength, 0.0, 1.0))
	return mean_seconds / frequency
