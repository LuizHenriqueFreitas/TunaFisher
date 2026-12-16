class_name Hurtbox
extends Area3D
## Area that receives blows, like the revolver's shot, and passes the damage to the owner's Health.
## It sits on the hurtbox layer, where the weapons' aim looks.

signal hit(amount: float)

@export var health: Health


## Warns in the console when the area has no Health linked.
func _ready() -> void:
	if health == null:
		push_warning("Hurtbox without Health: the blows deal no damage.")


## Receives a blow: passes the damage to the Health, if any, and emits hit.
func take_hit(amount: float) -> void:
	if health != null:
		health.damage(amount)
	hit.emit(amount)
