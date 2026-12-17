class_name Storm
extends Node
## The night's storm: draws whether there will be one and when (StormRules), follows the NightClock
## and announces the strength from 0 to 1. The Night passes the strength on to the sky, the sway,
## the moon, the weather and the maintenance failures.

signal started
signal ended
signal strength_changed(strength: float)

const START_HINT: String = "The wind is picking up..."
const END_HINT: String = "The storm is passing."
## Smallest announced change: each announcement redoes the sky's lighting, so it is not worth doing
## every frame.
const STRENGTH_STEP: float = 0.01

@export var night_clock: NightClock
@export var settings: StormSettings
@export var hud_events: HudEvents
## How long, in seconds, the start and end hints stay on screen.
@export var hint_seconds: float = 3.0

## The storm drawn for this night. Without a draw, there is no storm.
var plan: StormPlan = StormPlan.new()
var strength: float = 0.0

var _active: bool = false


## Without NightClock or StormSettings, warns and turns off the storm.
func _ready() -> void:
	if night_clock == null or settings == null:
		push_warning("Storm without NightClock or StormSettings: there is no storm.")
		set_process(false)


## Follows the night's clock and announces the start and end of the storm. Emits strength_changed
## when the strength changes at least STRENGTH_STEP, and also on reaching 0 or 1.
func _process(_delta: float) -> void:
	if not plan.has_storm:
		return
	var elapsed: float = night_clock.progress * night_clock.duration_seconds
	_update_active(elapsed)
	var new_strength: float = StormRules.strength(elapsed, plan, settings.ramp_seconds)
	var reached_an_end: bool = (
		new_strength != strength and (new_strength == 0.0 or new_strength == 1.0)
	)
	if absf(new_strength - strength) >= STRENGTH_STEP or reached_an_end:
		strength = new_strength
		strength_changed.emit(strength)


## Draws this night's storm. Called by the Night in _ready.
func roll(night_number: int, rng: RandomNumberGenerator) -> void:
	if night_clock == null or settings == null:
		return
	plan = StormRules.plan(night_number, night_clock.duration_seconds, settings, rng)


## The storm is happening now.
func is_active() -> bool:
	return _active


## Updates _active (read by is_active) and, only on turning active or inactive, emits started/ended
## and the hint.
func _update_active(elapsed: float) -> void:
	var active: bool = elapsed >= plan.start_seconds and elapsed < plan.end_seconds()
	if active == _active:
		return
	_active = active
	if active:
		started.emit()
		_hint(START_HINT)
	else:
		ended.emit()
		_hint(END_HINT)


## Asks the HUD, through HudEvents, to show the hint for hint_seconds; without HudEvents, does
## nothing.
func _hint(text: String) -> void:
	if hud_events != null:
		hud_events.hint_requested.emit(text, hint_seconds)
