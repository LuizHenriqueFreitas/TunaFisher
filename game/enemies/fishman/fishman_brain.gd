class_name FishmanBrain
extends RefCounted
## The fishman's behavior, without a scene: climbs aboard, chases, winds up and delivers the blow,
## is stunned by the flashlight (and immune for a while afterwards), flees when the light comes back
## and dies. The Fishman node reads the state to move and applies the damage when the blow hits.

signal state_changed(state: State)
signal attack_landed

enum State { CLIMBING, CHASING, WINDING_UP, RECOVERING, STUNNED, FLEEING, DEAD }

var state: State = State.CLIMBING
var climb_seconds: float = 1.5
## Distance, in meters, to start the blow and for it to hit.
var attack_range: float = 1.4
## Visible wind-up before the blow: the window for the player to flee or stun.
var windup_seconds: float = 0.6
var recover_seconds: float = 1.0
var stun_seconds: float = 1.0
## After a stun, light on the face does not stun it again for this long.
var stun_immunity_seconds: float = 2.0

var _state_seconds: float = 0.0
var _immunity_left: float = 0.0


## Passes the time, with the horizontal distance to the target.
func update(delta: float, distance_to_target: float) -> void:
	if state == State.DEAD:
		return
	_immunity_left = maxf(_immunity_left - delta, 0.0)
	_state_seconds += delta
	match state:
		State.CLIMBING:
			if _state_seconds >= climb_seconds:
				_enter(State.CHASING)
		State.CHASING:
			if distance_to_target <= attack_range:
				_enter(State.WINDING_UP)
		State.WINDING_UP:
			if _state_seconds >= windup_seconds:
				# It only hits if the target is still close: it is possible to escape during the
				# wind-up.
				if distance_to_target <= attack_range:
					attack_landed.emit()
				_enter(State.RECOVERING)
		State.RECOVERING:
			if _state_seconds >= recover_seconds:
				_enter(State.CHASING)
		State.STUNNED:
			if _state_seconds >= stun_seconds:
				_immunity_left = stun_immunity_seconds
				_enter(State.CHASING)


## Light on the face. Returns true if it stunned: it does not apply while climbing, fleeing, dead,
## already stunned or during the immunity.
func stun() -> bool:
	if _immunity_left > 0.0:
		return false
	if state in [State.CLIMBING, State.STUNNED, State.FLEEING, State.DEAD]:
		return false
	_enter(State.STUNNED)
	return true


## The boat's light came back: flees to the sea and does not turn back.
func flee() -> void:
	if state != State.FLEEING and state != State.DEAD:
		_enter(State.FLEEING)


## Goes to DEAD from any state; no effect if already dead.
func kill() -> void:
	if state != State.DEAD:
		_enter(State.DEAD)


## True if it is moving: chasing or fleeing.
func is_moving() -> bool:
	return state == State.CHASING or state == State.FLEEING


## Changes to new_state, resets the time in the state and emits state_changed.
func _enter(new_state: State) -> void:
	state = new_state
	_state_seconds = 0.0
	state_changed.emit(new_state)
