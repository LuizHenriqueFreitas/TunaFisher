class_name StormPlan
extends RefCounted
## The storm drawn for a night: whether there will be one, when it starts and how long it lasts, in
## seconds since the start of the night.

var has_storm: bool = false
var start_seconds: float = 0.0
var duration_seconds: float = 0.0


## Second of the night at which the storm ends.
func end_seconds() -> float:
	return start_seconds + duration_seconds
