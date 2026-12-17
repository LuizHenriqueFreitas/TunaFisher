class_name FishingFight
extends RefCounted
## The reel of the hooked fish (pure rules): the player waits, and every so often a wheel QTE
## (SkillCheck) shows up that they have to hit. The number and the difficulty come from the fish's
## level. At any moment in which the misses exceed the hits, the fish escapes; with all QTEs
## resolved without that, the fish is caught.

## A QTE showed up; the HUD draws the wheel by reading [param check].
signal check_started(check: SkillCheck)
## The QTE ended; [param hit] says whether it was a hit.
signal check_finished(hit: bool)

enum State { WAITING, CHECKING, CAUGHT, ESCAPED }

var state: State = State.WAITING
var fish: FishData
var hits: int = 0
var misses: int = 0
## Result of each QTE already resolved, in order (true = hit), for the HUD.
var history: Array[bool] = []
## How many QTEs the reel has in total.
var total: int
## The QTE in progress; null outside the CHECKING state.
var current_check: SkillCheck

var _fishing_power: float
var _rng: RandomNumberGenerator
var _wait_left: float


## Creates the reel with the first QTE still to come, at the drawn time.
func _init(hooked_fish: FishData, fishing_power: float, rng: RandomNumberGenerator) -> void:
	fish = hooked_fish
	_fishing_power = fishing_power
	_rng = rng
	total = FightRules.qte_count(fish.level)
	_roll_wait()


## Fraction of the reel already resolved, from 0 to 1; pulls the hook close to the rod.
func progress() -> float:
	return float(hits + misses) / float(total)


## Says whether the reel is over.
func is_finished() -> bool:
	return state == State.CAUGHT or state == State.ESCAPED


## Advances the wait or the QTE in progress. A QTE that ends without a click counts as a miss.
func update(delta: float) -> void:
	match state:
		State.WAITING:
			_wait_left -= delta
			if _wait_left <= 0.0:
				_start_check()
		State.CHECKING:
			current_check.update(delta)
			if current_check.state != SkillCheck.State.RUNNING:
				_resolve_check()


## The player's click. Only applies with a QTE in progress; outside one, it is ignored.
func press() -> void:
	if state != State.CHECKING:
		return
	current_check.press()
	if current_check.state != SkillCheck.State.RUNNING:
		_resolve_check()


## Give up: the fish escapes. After the end, does nothing.
func give_up() -> void:
	if not is_finished():
		_finish(State.ESCAPED)


## Draws the wait until the next QTE, within the fish level's interval.
func _roll_wait() -> void:
	var wait_range: Vector2 = FightRules.wait_range(fish.level)
	_wait_left = _rng.randf_range(wait_range.x, wait_range.y)


## Creates the QTE with the level's speed and zone and announces it.
func _start_check() -> void:
	current_check = SkillCheck.new(
		_rng, FightRules.marker_speed(fish.level), FightRules.zone_size(fish.level, _fishing_power)
	)
	state = State.CHECKING
	check_started.emit(current_check)


## Counts the hit or the miss of the QTE that ended, keeps it in the history and decides: misses
## above the hits, the fish escapes; all resolved, it is caught; otherwise, waits for the next one.
func _resolve_check() -> void:
	var hit: bool = current_check.state == SkillCheck.State.HIT
	history.append(hit)
	if hit:
		hits += 1
	else:
		misses += 1
	current_check = null
	check_finished.emit(hit)
	if misses > hits:
		_finish(State.ESCAPED)
	elif hits + misses >= total:
		_finish(State.CAUGHT)
	else:
		state = State.WAITING
		_roll_wait()


## Ends the reel in the final state.
func _finish(final_state: State) -> void:
	state = final_state
	current_check = null
