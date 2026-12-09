extends Node2D

@export var X_LOOKAHEAD = 1.5
@export var Y_LOOKAHEAD = 0.1

var shakeTime: float = 0.0
var intensity: float = 3.0
func Shake(time: float = 1.0, intensity_in: float = 1.0):
	shakeTime = time
	intensity = intensity_in

func _physics_process(delta: float) -> void:
	position.x = %player.velocity.x / 10 * X_LOOKAHEAD
	position.y = %player.velocity.y / 10 * Y_LOOKAHEAD
	if shakeTime > 0.0:
		position.x += randf_range(-intensity * 10, intensity * 10)
		position.y += randf_range(-intensity * 10, intensity * 10)
		shakeTime -= delta
