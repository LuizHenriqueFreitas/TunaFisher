class_name WallClock
extends Node3D
## The cabin's analog clock. Shows the game time read from the NightClock.

@export var night_clock: NightClock

@onready var _hour_hand: Node3D = $HourHand
@onready var _minute_hand: Node3D = $MinuteHand


## Warns if the NightClock is missing, without which the hands stay still.
func _ready() -> void:
	if night_clock == null:
		push_warning("WallClock without NightClock: the hands stay still.")


## Turns the hands according to the game time.
func _process(_delta: float) -> void:
	if night_clock == null:
		return
	var angles: Vector2 = NightTimeRules.hand_angles(night_clock.clock_minutes())
	# The dial faces +Z; a positive rotation around Z would be counterclockwise for whoever sees it.
	_hour_hand.rotation.z = -angles.x
	_minute_hand.rotation.z = -angles.y
