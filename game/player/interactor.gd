class_name Interactor
extends RayCast3D
## The player's interaction crosshair: finds the Interactable ahead, announces the available action
## on the HUD and runs it with E. Long actions require holding E without taking the crosshair off
## the target; the progress goes to the HUD. Notifies the object when the crosshair leaves it.

const HOLD_PROMPT_FORMAT: String = "%s (hold)"

@export var hands: Hands
@export var hud_events: HudEvents

## Interactable under the crosshair, whether it has an action available or not.
var _target: Interactable
## Interactable under the crosshair with an action available.
var _focused: Interactable
var _prompt: String = ""
var _hold: InteractionHold = InteractionHold.new()
## Target of the action being held. Another target with the same text (another bulb) does not
## continue.
var _hold_target: Interactable


## Turns off the crosshair when Hands or HudEvents is missing.
func _ready() -> void:
	if hands == null or hud_events == null:
		push_warning("Interactor without Hands or HudEvents: the interaction does not work.")
		set_physics_process(false)
		set_process_unhandled_input(false)


## Finds the Interactable under the crosshair, tells the previous target it lost focus, updates the
## hint on the HUD and advances the held action.
func _physics_process(delta: float) -> void:
	var target: Interactable = get_collider() as Interactable
	if target != _target:
		# The previous target may have been freed (a fish picked up from the deck, for example).
		if is_instance_valid(_target):
			_target.focus_exited()
		_target = target
	var prompt: String = target.get_prompt(hands) if target != null else ""
	_focused = target if not prompt.is_empty() else null
	if prompt != _prompt:
		_prompt = prompt
		hud_events.prompt_changed.emit(_prompt_text())
	_update_hold(delta)


## The E key runs the target's action at once or, if it requires holding, starts counting the time.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"interact") or _focused == null:
		return
	var hold_seconds: float = _focused.get_hold_seconds(hands)
	if hold_seconds <= 0.0:
		_focused.interact(hands)
	else:
		_hold.start(hold_seconds)
		_hold_target = _focused
	get_viewport().set_input_as_handled()


## Returns the HUD hint, with "(hold)" if the action requires holding; empty without a target.
func _prompt_text() -> String:
	if _focused == null:
		return ""
	if _focused.get_hold_seconds(hands) > 0.0:
		return HOLD_PROMPT_FORMAT % _prompt
	return _prompt


## Advances the held action and updates the progress on the HUD; cancels if E was released or the
## target changed, and runs it on completion.
func _update_hold(delta: float) -> void:
	if not _hold.is_active():
		return
	# Releasing E, taking the crosshair off the target or the action ceasing to exist cancel the
	# progress.
	if _focused == null or _focused != _hold_target or not Input.is_action_pressed(&"interact"):
		_hold.cancel()
		_hold_target = null
		hud_events.hold_progress_changed.emit(0.0)
		return
	if _hold.advance(delta):
		_hold_target = null
		hud_events.hold_progress_changed.emit(0.0)
		_focused.interact(hands)
	else:
		hud_events.hold_progress_changed.emit(_hold.ratio())
