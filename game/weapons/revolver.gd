class_name Revolver
extends Node3D
## Revolver in the right hand. The left button shoots at once through the aim at the center of the
## screen, and R reloads (shooting without a round also reloads). The reserve is infinite; the rules
## live in RevolverState.

@export var hands: Hands
@export var hud_events: HudEvents
@export var damage: float = 25.0
@export var capacity: int = 6
@export var fire_interval: float = 0.35
@export var reload_seconds: float = 2.0
## How long the muzzle flash light stays on, in seconds.
@export var muzzle_flash_seconds: float = 0.05
@export var recoil_degrees: float = 8.0
@export var recoil_seconds: float = 0.15

## Created in _ready, with the inspector's values.
var state: RevolverState

var _rest_rotation: Vector3
var _recoil_tween: Tween

@onready var _model: Node3D = $Model
@onready var _aim: RayCast3D = $Aim
@onready var _muzzle_flash: OmniLight3D = $Model/MuzzleFlash


## Creates the RevolverState and connects the signals. Without Hands or HudEvents, hides the
## revolver, turns off the input and warns.
func _ready() -> void:
	state = RevolverState.new(capacity, fire_interval, reload_seconds)
	_rest_rotation = _model.rotation
	_muzzle_flash.visible = false
	if hands == null or hud_events == null:
		push_warning("Revolver without Hands or HudEvents: the revolver does not work.")
		_model.hide()
		set_process_unhandled_input(false)
		return
	state.changed.connect(_announce_ammo)
	hands.changed.connect(_on_hands_changed)
	_on_hands_changed()
	_announce_ammo()


## Changes damage, cylinder, fire rate and reload and reloads the cylinder (the run's bonus, after
## _ready).
func configure(
	new_damage: float, new_capacity: int, new_interval: float, new_reload: float
) -> void:
	damage = new_damage
	capacity = new_capacity
	fire_interval = new_interval
	reload_seconds = new_reload
	if state != null and state.changed.is_connected(_announce_ammo):
		state.changed.disconnect(_announce_ammo)
	state = RevolverState.new(capacity, fire_interval, reload_seconds)
	if hud_events != null:
		state.changed.connect(_announce_ammo)
		_announce_ammo()


## With the revolver in hand, the primary button shoots and R reloads.
func _unhandled_input(event: InputEvent) -> void:
	if not hands.state.is_tool_ready(HandsState.Tool.REVOLVER):
		return
	if event.is_action_pressed(&"primary_action"):
		_try_fire()
	elif event.is_action_pressed(&"reload"):
		state.start_reload()
	else:
		return
	get_viewport().set_input_as_handled()


## Advances the fire rate and the reload with the elapsed time.
func _process(delta: float) -> void:
	state.update(delta)


## Shoots through the aim, dealing damage to the Hurtbox hit. With the cylinder empty, reloads. With
## the fire rate or a reload in progress, does nothing.
func _try_fire() -> void:
	if state.loaded == 0:
		state.start_reload()
		return
	if not state.fire():
		return
	_show_muzzle_flash()
	_kick()
	_aim.force_raycast_update()
	var hurtbox: Hurtbox = _aim.get_collider() as Hurtbox
	if hurtbox != null:
		hurtbox.take_hit(damage)


## Lights the muzzle flash for muzzle_flash_seconds.
func _show_muzzle_flash() -> void:
	_muzzle_flash.visible = true
	get_tree().create_timer(muzzle_flash_seconds).timeout.connect(_muzzle_flash.hide)


## Tilts the revolver up and returns it to the rest position, like a recoil.
func _kick() -> void:
	if _recoil_tween != null:
		_recoil_tween.kill()
	_model.rotation = _rest_rotation + Vector3(deg_to_rad(recoil_degrees), 0.0, 0.0)
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(_model, "rotation", _rest_rotation, recoil_seconds)


## Notifies the HUD of the ammo in the cylinder and whether it is reloading.
func _announce_ammo() -> void:
	hud_events.ammo_changed.emit(state.loaded, state.capacity, state.is_reloading())


## Shows the revolver only when it is the tool in hand; on putting it away, cancels the reload.
func _on_hands_changed() -> void:
	var in_hand: bool = hands.state.is_tool_ready(HandsState.Tool.REVOLVER)
	_model.visible = in_hand
	if not in_hand:
		state.cancel_reload()
