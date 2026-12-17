class_name DifficultyCurve
extends Resource
## How the night gets harder over the run. Almost everything is a multiplier over the inspector's
## values (1 = no change); the storm chance is the direct value, from 0 to 1.
## The order size grows on its own (OrderRules).

## Multiplies the intervals between fishman spawns (smaller = more frequent).
@export var fishman_spawn_interval: ScalingValue
## Multiplies the interval between flyers in the storm.
@export var flyer_spawn_interval: ScalingValue
## Multiplies the enemies' health.
@export var enemy_health: ScalingValue
## Multiplies the enemies' damage.
@export var enemy_damage: ScalingValue
## Multiplies the frequency of the generator's and the bulbs' failures.
@export var maintenance_failures: ScalingValue
## Multiplies the duration of the flashlight's battery.
@export var flashlight_battery: ScalingValue
## Storm chance on an allowed night, from 0 to 1.
@export var storm_chance: ScalingValue
## Multiplies the storm's duration.
@export var storm_duration: ScalingValue
