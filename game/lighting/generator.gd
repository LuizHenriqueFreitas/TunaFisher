class_name Generator
extends Interactable
## The boat's generator, at the stern. It burns fuel while running and breaks down by draw
## (MaintenanceFailures). It is maintained by holding E: with the fuel can in hand, refuels; with
## free hands, repairs. The status light and the fuel gauge show the state from afar.

signal running_changed(running: bool)

@export var fuel_can: ItemData
## How long a full tank lasts, in seconds of running.
@export var fuel_capacity_seconds: float = 150.0
@export var refuel_seconds: float = 3.0
@export var repair_seconds: float = 4.0
@export var running_color: Color = Color(0.2, 1.0, 0.3)
@export var broken_color: Color = Color(1.0, 0.15, 0.1)
@export var out_of_fuel_color: Color = Color(0.1, 0.1, 0.1)

## Created in _ready, with the inspector's capacity.
var state: GeneratorState
## Multiplies the refuel and repair times (the run's bonus: 0.5 is half).
var hold_multiplier: float = 1.0

var _status_material: StandardMaterial3D = StandardMaterial3D.new()

@onready var _status_lamp: MeshInstance3D = $StatusLamp
@onready var _fuel_fill: Node3D = $FuelGauge/Fill


## Creates the GeneratorState with the inspector's capacity and prepares the status light.
func _ready() -> void:
	if fuel_can == null:
		push_warning("Generator without fuel_can: the generator cannot be refueled.")
	state = GeneratorState.new(fuel_capacity_seconds)
	state.running_changed.connect(_on_state_running_changed)
	# Unshaded, so the status light is seen from afar in the dark.
	_status_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_status_lamp.material_override = _status_material
	_refresh_status()


## Burns fuel and adjusts the gauge's bar, hidden with the tank empty.
func _process(delta: float) -> void:
	state.consume(delta)
	var fuel: float = state.fuel_ratio()
	# A zero scale would leave the node's basis degenerate: with the tank empty, the bar just hides.
	_fuel_fill.visible = fuel > 0.0
	if fuel > 0.0:
		_fuel_fill.scale.x = fuel


## The generator is running: it has fuel and is not broken.
func is_running() -> bool:
	return state.is_running()


## Breaks the generator and updates the status light; if it stops running, emits running_changed.
func break_down() -> void:
	state.break_down()
	_refresh_status()


## Interaction hint: refuel with the fuel can in hand, or repair with free hands. Empty in the
## other cases.
func get_prompt(hands: Hands) -> String:
	if hands.state.is_carrying_item(fuel_can):
		return "Refuel generator" if state.needs_fuel() else ""
	if state.broken and hands.state.can_take_item():
		return "Repair generator"
	return ""


## Time, in seconds, the player holds E to refuel or repair.
func get_hold_seconds(hands: Hands) -> float:
	var seconds: float = (
		refuel_seconds if hands.state.is_carrying_item(fuel_can) else repair_seconds
	)
	return seconds * hold_multiplier


## With the fuel can in hand, refuels if the tank is not full (the can goes back empty and the hands
## are free); without the can, repairs if it is broken and with free hands. In the other cases does
## nothing.
func interact(hands: Hands) -> void:
	if hands.state.is_carrying_item(fuel_can):
		if not state.needs_fuel():
			return
		# The fuel can goes back empty to the cabin: the hands are free.
		hands.state.stop_carrying()
		state.refuel()
	elif state.broken and hands.state.can_take_item():
		state.repair()
	_refresh_status()


## Paints the status light: green if the generator runs, red if it is broken, off if it
## has no fuel.
func _refresh_status() -> void:
	if state.is_running():
		_status_material.albedo_color = running_color
	elif state.broken:
		_status_material.albedo_color = broken_color
	else:
		_status_material.albedo_color = out_of_fuel_color


## Updates the status light and relays the change through the running_changed signal.
func _on_state_running_changed(running: bool) -> void:
	_refresh_status()
	running_changed.emit(running)
