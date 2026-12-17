class_name FishingRod
extends Node3D
## Fishing rod in the right hand: the first click raises the rod and opens the power meter, the
## second swings it and, when it stops in front, releases the physical hook. The rod switches bait
## and drives the attempt, from the bite to the reel with QTEs. The rules live in FishingAttempt;
## only the input, the visuals and the messages come in here.

## The rod asks the camera to look at [param point] (the hook, on the hook set).
signal look_requested(point: Vector3)

## How far the rod's tip pulls back on the hook set, in meters, and how long the pull and return
## last.
const KICK_DISTANCE: float = 0.12
const KICK_OUT_SECONDS: float = 0.08
const KICK_BACK_SECONDS: float = 0.3
## Line length, in meters, the hook reaches with the reel complete.
const REEL_END_LENGTH: float = 2.5
## Distance, in meters, the hook keeps from a wall between the eye and the rod's tip; larger
## than its collision radius (0.06 m).
const RELEASE_MARGIN: float = 0.1

@export var hands: Hands
@export var hud_events: HudEvents
@export var baits: Array[BaitData] = []
## Enlarges the hit zone of the reel's QTEs. Cards and upgrades will increase it.
@export var fishing_power: float = 1.0
## Chance, from 0 to 1, that a caught fish comes in pairs (legendary card).
@export var double_catch_chance: float = 0.0
## How long, in seconds, the result messages stay on screen.
@export var result_hint_seconds: float = 2.5
@export_group("Cast")
## Speed of the power meter, in tracks per second.
@export var meter_speed: float = 1.6
## The hook's speed at the minimum and maximum power, in m/s. The range has no limit: it comes
## from the speed, the air drag and gravity (at 30°, 6 m/s gives about 6 m, 20 m/s about 25 m and
## 40 m/s about 47 m, counted from the player).
@export var min_cast_speed: float = 6.0
@export var max_cast_speed: float = 40.0
## Angle, above the horizontal, at which the hook leaves.
@export var cast_angle_degrees: float = 30.0
## Distance, in meters, of the water where the hook lands at which the wait for the bite drops by
## half.
@export var bite_half_distance: float = 30.0
## Floor of the bite wait's multiplier, from 0 to 1: however far it lands, the fish does not
## bite before that.
@export var min_bite_multiplier: float = 0.2

var _bait_index: int = 0
var _attempt: FishingAttempt
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _meter_open: bool = false
var _fight_start_length: float = 0.0
var _kick_tween: Tween

@onready var _model: Node3D = $Grip/Model
@onready var _tip: Marker3D = $Grip/Model/Tip
@onready var _hook: FishingHook = $FishingHook
@onready var _swing: RodSwing = $RodSwing


## Connects the hook, the rod's gesture and hands.changed and shows the initial bait on the HUD.
## Without Hands, HudEvents or baits, logs a warning to the console and the rod does not work.
func _ready() -> void:
	_rng.randomize()
	if hands == null or hud_events == null or baits.is_empty():
		push_warning("FishingRod without Hands, HudEvents or baits: the rod does not work.")
		return
	_hook.landed.connect(_on_hook_landed)
	_hook.landed_on_boat.connect(_on_hook_landed_on_boat)
	_hook.lost.connect(_on_hook_lost)
	_swing.released.connect(_on_swing_released)
	hands.changed.connect(_on_hands_changed)
	_on_hands_changed()
	hud_events.bait_changed.emit(_current_bait().display_name)


## With the rod in hand: primary opens the meter (no attempt) or acts on the attempt (lock the
## power, set the hook, answer the QTE); secondary gives up, if there is an attempt; the bait key
## switches the bait, only without an attempt.
func _unhandled_input(event: InputEvent) -> void:
	if hands == null or baits.is_empty() or not hands.state.is_tool_ready(HandsState.Tool.ROD):
		return
	if event.is_action_pressed(&"primary_action"):
		if _attempt == null:
			_start_attempt()
		else:
			_attempt.press()
	elif event.is_action_pressed(&"secondary_action") and _attempt != null:
		_attempt.cancel()
	elif event.is_action_pressed(&"cycle_bait") and _attempt == null:
		_bait_index = posmod(_bait_index + 1, baits.size())
		hud_events.bait_changed.emit(_current_bait().display_name)
	else:
		return
	get_viewport().set_input_as_handled()


## Advances the attempt in progress every frame.
func _process(delta: float) -> void:
	if _attempt != null:
		_attempt.update(delta)


## Creates the attempt, occupies the hands, raises the rod and opens the power meter on the HUD.
func _start_attempt() -> void:
	_attempt = FishingAttempt.new(
		_current_bait().fish,
		fishing_power,
		_rng,
		meter_speed,
		bite_half_distance,
		min_bite_multiplier
	)
	_attempt.state_changed.connect(_on_attempt_state_changed)
	hands.state.tool_busy = true
	_swing.raise()
	_meter_open = true
	hud_events.cast_meter_started.emit(_attempt.cast_meter)
	hud_events.hint_requested.emit("Click again to cast.", 0.0)


## Returns the currently selected bait.
func _current_bait() -> BaitData:
	return baits[_bait_index]


## Throws the hook toward where the camera looks, with the speed the locked power gives. It leaves
## from the rod's tip, or from before the wall that is between the eye and it.
func _launch_hook() -> void:
	var facing: Vector3 = -global_basis.z
	var velocity: Vector3 = CastRules.launch_velocity(
		facing, _attempt.cast_power, min_cast_speed, max_cast_speed, cast_angle_degrees
	)
	_hook.launch(_release_point(), velocity)


## Point the hook leaves from: the rod's tip, pulled back if it went through a wall or the railing
## (the rod is attached to the camera and collides with nothing).
func _release_point() -> Vector3:
	# The rod is a child of the camera with no offset, so its origin is the player's eye.
	var eye: Vector3 = global_position
	var tip: Vector3 = _tip.global_position
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		eye, tip, PhysicsLayers.WORLD
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	var hit_position: Vector3 = hit["position"] if not hit.is_empty() else tip
	return CastRules.release_point(eye, tip, not hit.is_empty(), hit_position, RELEASE_MARGIN)


## Closes the meter on the HUD, if it is open.
func _close_meter() -> void:
	if _meter_open:
		_meter_open = false
		hud_events.cast_meter_finished.emit()


## Reacts to each state of the attempt: on locking the power, swings the rod (the hook leaves at the
## end of the swing, in _on_swing_released); on the bite, sinks the bobber and asks for the hook
## set; on the reel, gives the small tug, turns the camera to the hook and opens its HUD; in the
## final states, ends through _finish.
func _on_attempt_state_changed(state: FishingAttempt.State) -> void:
	match state:
		FishingAttempt.State.CASTING:
			_close_meter()
			hud_events.hint_requested.emit("", 0.0)
			_swing.swing()
		FishingAttempt.State.WAITING:
			hud_events.hint_requested.emit("Waiting for a bite...", 0.0)
		FishingAttempt.State.BITING:
			_hook.set_biting(true)
			hud_events.hint_requested.emit("Something's biting! Click to hook it.", 0.0)
		FishingAttempt.State.REELING:
			hud_events.hint_requested.emit("", 0.0)
			_start_fight()
		FishingAttempt.State.CAUGHT:
			_finish("You caught a %s!" % _attempt.fish.display_name)
		FishingAttempt.State.ESCAPED:
			_finish("It got away...")
		FishingAttempt.State.CANCELLED:
			_finish("")


## Starts the reel: the rod gives a small tug, the camera turns to the hook, the HUD shows the QTEs
## and each resolved QTE brings the hook closer.
func _start_fight() -> void:
	_fight_start_length = _hook.line_length
	_attempt.fight.check_finished.connect(_on_fight_check_finished)
	hud_events.fight_started.emit(_attempt.fight)
	_kick_rod()
	look_requested.emit(_hook.global_position)


## The rod pulls back and returns, the small tug of someone who feels the fish take the hook.
func _kick_rod() -> void:
	if _kick_tween != null:
		_kick_tween.kill()
	var rest: Vector3 = _model.position
	_kick_tween = create_tween()
	_kick_tween.tween_property(
		_model, "position", rest + Vector3(0.0, 0.0, KICK_DISTANCE), KICK_OUT_SECONDS
	)
	_kick_tween.tween_property(_model, "position", rest, KICK_BACK_SECONDS)


## Each resolved QTE shortens the line: the hook comes close to the rod as the reel advances.
func _on_fight_check_finished(_hit: bool) -> void:
	_hook.reel_to(lerpf(_fight_start_length, REEL_END_LENGTH, _attempt.fight.progress()))


## The rod stopped in front at the end of the swing: releases the hook, if the attempt still awaits
## it.
func _on_swing_released() -> void:
	if _attempt != null and _attempt.state == FishingAttempt.State.CASTING:
		_launch_hook()


## The hook touched the water at [param landing_point]: passes to the attempt the horizontal
## distance to the player (the rod is on the camera, above the body), and it starts waiting for
## the bite.
func _on_hook_landed(landing_point: Vector3) -> void:
	if _attempt != null:
		var offset: Vector3 = landing_point - global_position
		_attempt.land(Vector2(offset.x, offset.z).length())


## The hook settled on the boat without finding the sea: reels in the line and says it fell on the
## deck.
func _on_hook_landed_on_boat() -> void:
	_cancel_cast("The hook landed on the boat.")


## The hook did not land in time and was lost: reels in the line and says where to cast.
func _on_hook_lost() -> void:
	_cancel_cast("Cast over the water.")


## Cancels the attempt in progress and shows [param message] on the HUD.
func _cancel_cast(message: String) -> void:
	if _attempt == null:
		return
	_attempt.cancel()
	hud_events.hint_requested.emit(message, result_hint_seconds)


## Ends the attempt: stows the hook, puts the rod at rest, closes the meter and the reel's HUD (if
## they were open), frees the hands, shows the message and, if caught, hands over the fish,
## sometimes in pairs.
func _finish(message: String) -> void:
	var caught_fish: FishData = (
		_attempt.fish if _attempt.state == FishingAttempt.State.CAUGHT else null
	)
	if _attempt.fight != null:
		hud_events.fight_finished.emit()
	_close_meter()
	_attempt = null
	_hook.stow()
	_swing.reset()
	hands.state.tool_busy = false
	hud_events.hint_requested.emit(message, result_hint_seconds)
	# The fish only goes to the hands after the rod frees the hands.
	if caught_fish != null:
		var amount: int = 2 if _rng.randf() < double_catch_chance else 1
		hands.carry_item(caught_fish, amount)


## Shows the rod only when it is the tool in hand; putting it away with the line in the water
## cancels the attempt.
func _on_hands_changed() -> void:
	_model.visible = hands.state.is_tool_ready(HandsState.Tool.ROD)
	# Drawing the revolver with the line in the water reels in the line: the fish in progress is
	# lost.
	if _attempt != null and hands.state.tool != HandsState.Tool.ROD:
		_attempt.cancel()
