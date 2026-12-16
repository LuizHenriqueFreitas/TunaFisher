class_name FlyerBrain
extends RefCounted
## The storm flyer's behavior, without a scene: arrives flying, circles the boat, warns and
## dives at a target (the player or a bulb), climbs back up and repeats. It leaves when the
## storm ends. The Flyer node moves, tells when it has reached each point and applies the blow.

signal state_changed(state: State)

enum State { ARRIVING, CIRCLING, WARNING, DIVING, RETURNING, LEAVING, DEAD }
enum Target { NONE, PLAYER, BULB }

var state: State = State.ARRIVING
## Target of the current dive, chosen at the end of the circle.
var target: Target = Target.NONE
## Warning before the dive: the window for the player to take cover or shoot.
var warning_seconds: float = 0.6

var _state_seconds: float = 0.0
var _circle_seconds: float = 0.0


## Target of the dive: the player or a good bulb, if they are in sight. With both in sight,
## [param roll] (from 0 to 1) below [param player_chance] chooses the player.
static func pick_target(
	player_visible: bool, bulb_visible: bool, roll: float, player_chance: float
) -> Target:
	if player_visible and bulb_visible:
		return Target.PLAYER if roll < player_chance else Target.BULB
	if player_visible:
		return Target.PLAYER
	if bulb_visible:
		return Target.BULB
	return Target.NONE


## Passes the time. At the end of the circle chooses the target; with no target in sight, keeps
## circling.
func update(
	delta: float, player_visible: bool, bulb_visible: bool, roll: float, player_chance: float
) -> void:
	if state == State.DEAD:
		return
	_state_seconds += delta
	match state:
		State.CIRCLING:
			if _state_seconds >= _circle_seconds:
				target = pick_target(player_visible, bulb_visible, roll, player_chance)
				if target == Target.NONE:
					_state_seconds = 0.0
				else:
					_enter(State.WARNING)
		State.WARNING:
			if _state_seconds >= warning_seconds:
				_enter(State.DIVING)


## Reached the circle above the boat: circles for [param circle_seconds].
func arrived(circle_seconds: float) -> void:
	if state == State.ARRIVING:
		_start_circling(circle_seconds)


## The dive ended, having hit or not: climbs back up.
func dive_finished() -> void:
	if state == State.DIVING:
		_enter(State.RETURNING)


## Back at the circle's height: circles again for [param circle_seconds].
func returned(circle_seconds: float) -> void:
	if state == State.RETURNING:
		_start_circling(circle_seconds)


## The storm ended: leaves from wherever it is.
func leave() -> void:
	if state != State.LEAVING and state != State.DEAD:
		_enter(State.LEAVING)


## Dies, from any state.
func kill() -> void:
	if state != State.DEAD:
		_enter(State.DEAD)


## Starts circling for [param circle_seconds], with no target chosen.
func _start_circling(circle_seconds: float) -> void:
	_circle_seconds = circle_seconds
	target = Target.NONE
	_enter(State.CIRCLING)


## Changes to new_state, resets the time in the state and emits state_changed.
func _enter(new_state: State) -> void:
	state = new_state
	_state_seconds = 0.0
	state_changed.emit(new_state)
