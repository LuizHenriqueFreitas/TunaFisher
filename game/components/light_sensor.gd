class_name LightSensor
extends Area3D
## Area that senses the flashlight's beam, like the fishman's face. It sits on the
## light_sensor layer, where the flashlight looks.

signal lit


## Called by the flashlight every physics frame in which the beam reaches the sensor.
func expose_to_light() -> void:
	lit.emit()
