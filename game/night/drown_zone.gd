class_name DrownZone
extends Area3D
## Volume under the sea's surface. The player who enters it has drowned.
## It sits inside the OutsideWorld to follow the sea's height and the sway.

signal player_drowned


## Listens to whoever enters the volume.
func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Announces the drowning when the body that entered is the player.
func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_drowned.emit()
