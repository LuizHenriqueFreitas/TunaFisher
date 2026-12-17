class_name Bulb
extends Interactable
## A bulb of the boat. Lights up when it is good and gets power from the generator. Burns out by
## draw (and, in M6, by the flyer's attack) and is replaced by holding E with a spare bulb.

signal changed

@export var spare_bulb: ItemData
@export var replace_seconds: float = 2.0
@export var light_range: float = 6.0
@export var light_energy: float = 1.2
@export var glow_color: Color = Color(1.0, 0.86, 0.62)
@export var glass_color: Color = Color(0.45, 0.45, 0.42)
@export var burnt_glass_color: Color = Color(0.06, 0.06, 0.06)

## Multiplies the replacement time (the run's bonus: 0.5 is half).
var hold_multiplier: float = 1.0

var _broken: bool = false
var _powered: bool = false
# Each bulb's own material; the emission stays always on so only the color changes, without
# recompiling the shader on each change.
var _glass_material: StandardMaterial3D = StandardMaterial3D.new()

@onready var _light: OmniLight3D = $Light
@onready var _glass: MeshInstance3D = $Glass


## Applies the inspector's range, energy and color to the light and prepares the glass material.
func _ready() -> void:
	if spare_bulb == null:
		push_warning("Bulb without spare_bulb: the bulb cannot be replaced.")
	_light.omni_range = light_range
	_light.light_energy = light_energy
	_light.light_color = glow_color
	_glass_material.emission_enabled = true
	_glass.material_override = _glass_material
	_refresh()


## The bulb is burned out.
func is_broken() -> bool:
	return _broken


## The bulb is lit: it has power and is not burned out.
func is_lit() -> bool:
	return _powered and not _broken


## Turns on or cuts the power coming from the generator.
func set_powered(powered: bool) -> void:
	_powered = powered
	_refresh()


## Burns out the bulb and announces it through the changed signal. Ignored if it is already burned
## out.
func burn_out() -> void:
	if _broken:
		return
	_broken = true
	_refresh()
	changed.emit()


## Interaction hint: replace the bulb. Empty if it is not burned out or the hands do not have the
## spare.
func get_prompt(hands: Hands) -> String:
	if not _can_replace(hands):
		return ""
	return "Replace bulb"


## Time, in seconds, the player holds E to replace the bulb.
func get_hold_seconds(_hands: Hands) -> float:
	return replace_seconds * hold_multiplier


## Spends the spare bulb from the hands and fixes the bulb.
func interact(hands: Hands) -> void:
	if not _can_replace(hands):
		return
	hands.state.stop_carrying()
	_broken = false
	_refresh()
	changed.emit()


## The bulb is burned out and the hands carry the spare bulb.
func _can_replace(hands: Hands) -> bool:
	return _broken and hands.state.is_carrying_item(spare_bulb)


## Updates the light (visible only if lit), the glass's color (according to burned out) and its glow
## (only if lit).
func _refresh() -> void:
	_light.visible = is_lit()
	_glass_material.albedo_color = burnt_glass_color if _broken else glass_color
	_glass_material.emission = glow_color if is_lit() else Color.BLACK
