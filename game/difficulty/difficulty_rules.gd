class_name DifficultyRules
extends RefCounted
## Pure rule of the difficulty per night.


## Value of [param scaling] on night [param night] (the first is 1), without going past the limit.
static func value(scaling: ScalingValue, night: int) -> float:
	var raw: float = scaling.first_night_value + scaling.per_night * maxi(night - 1, 0)
	if scaling.per_night >= 0.0:
		return minf(raw, scaling.limit)
	return maxf(raw, scaling.limit)
