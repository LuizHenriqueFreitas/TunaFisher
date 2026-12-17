class_name Flashlight
extends Node3D
## Flashlight in the left hand: turns on and off with F and drains the battery only when lit. It
## works with the hands in any mode. It serves to see and, through the LightStun child, to stun the
## fishman; it does not count toward the boat's light level. The battery only recharges at the
## cabin's battery box.

## Seconds of light with a full battery. The rare card and the difficulty per night (M7) change it.
@export var battery_seconds: float = 90.0
@export var hud_events: HudEvents
## How long, in seconds, the empty battery warning stays on screen.
@export var empty_hint_seconds: float = 2.0

## Created in _ready, with the inspector's capacity.
var battery: FlashlightBattery

# Whole percentage already shown: the HUD is only notified when it changes, not every frame.
var _shown_percent: int = -1

@onready var _beam: SpotLight3D = $Beam
@onready var _light_stun: LightStun = $LightStun


## Creates the battery with the inspector's capacity and turns off the beam and the stun. Notifies
## the HUD of the charge; without HudEvents, only emits a warning in the console.
func _ready() -> void:
	if hud_events == null:
		push_warning("Flashlight without HudEvents: the battery does not show on screen.")
	battery = FlashlightBattery.new(battery_seconds)
	_set_on(false)
	_announce_battery()


## F turns the beam on or off. With the battery empty, shows the warning instead of turning on.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"toggle_flashlight"):
		return
	if is_on():
		_set_on(false)
	elif battery.is_empty():
		_hint("The batteries are dead.")
	else:
		_set_on(true)
	get_viewport().set_input_as_handled()


## Drains the battery with the beam lit. When the charge runs out, turns off the flashlight and
## shows the warning on screen.
func _process(delta: float) -> void:
	if is_on() and battery.drain(delta):
		_set_on(false)
		_hint("The flashlight died.")
	_announce_battery()


## The beam is lit.
func is_on() -> bool:
	return _beam.visible


## Changes the battery's capacity and leaves it full (the run's bonus and the night's difficulty,
## after _ready).
func set_battery_seconds(seconds: float) -> void:
	battery_seconds = seconds
	battery = FlashlightBattery.new(seconds)
	_announce_battery()


## New batteries: the battery comes back full.
func recharge() -> void:
	battery.recharge()
	_announce_battery()


## Turns the beam on or off and, together with it, the LightStun's stun.
func _set_on(on: bool) -> void:
	_beam.visible = on
	_light_stun.enabled = on


## Notifies the HUD of the charge, only when the whole percentage changed.
func _announce_battery() -> void:
	if hud_events == null:
		return
	var percent: int = roundi(battery.ratio() * 100.0)
	if percent != _shown_percent:
		_shown_percent = percent
		hud_events.battery_changed.emit(battery.ratio())


## Shows a short warning on screen, if there is a HUD.
func _hint(text: String) -> void:
	if hud_events != null:
		hud_events.hint_requested.emit(text, empty_hint_seconds)
