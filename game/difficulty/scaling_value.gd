class_name ScalingValue
extends Resource
## A value that changes each night: it is [member first_night_value] on night 1, adds
## [member per_night] on each following night and stops at [member limit] (maximum when it grows,
## minimum when it drops).

@export var first_night_value: float = 1.0
@export var per_night: float = 0.0
@export var limit: float = 1.0
