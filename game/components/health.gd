class_name Health
extends Node
## Health of a character (player or enemy). The rules live in HealthState. With
## hud_events set (only on the player), it announces the health and the damage on the HUD.

signal changed(current: float, maximum: float)
signal damaged(amount: float)
signal died

@export var max_health: float = 100.0
## Health per second recovered after regen_delay_seconds without damage. 0 turns it off.
@export var regen_per_second: float = 0.0
@export var regen_delay_seconds: float = 0.0
@export var hud_events: HudEvents

## Created in _ready, with the inspector's values.
var state: HealthState


## Creates the HealthState with the inspector's values, relays its signals and announces the initial
## health in changed and, if there is one, on the HUD.
func _ready() -> void:
	state = HealthState.new(max_health, regen_per_second, regen_delay_seconds)
	state.changed.connect(_on_state_changed)
	state.died.connect(died.emit)
	_on_state_changed()


## Passes the time to the HealthState's regeneration.
func _process(delta: float) -> void:
	state.update(delta)


## Changes the max health and fills the health. Used for the run's bonuses and the night's
## difficulty, after _ready.
func set_max_health(value: float) -> void:
	max_health = value
	state.reset_max(value)


## Says whether the health ran out.
func is_dead() -> bool:
	return state.is_dead()


## Takes health and announces the damage; if the health reaches zero, emits died. Ignored after
## death or with zero or negative damage.
func damage(amount: float) -> void:
	if state.is_dead() or amount <= 0.0:
		return
	state.damage(amount)
	damaged.emit(amount)
	if hud_events != null:
		hud_events.player_damaged.emit()


## Relays the current health to the changed signal and, if there is one, to the HUD.
func _on_state_changed() -> void:
	changed.emit(state.current, state.max_health)
	if hud_events != null:
		hud_events.health_changed.emit(state.current, state.max_health)
