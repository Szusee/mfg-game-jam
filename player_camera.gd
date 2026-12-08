extends Node2D

@export var X_LOOKAHEAD = 1.5
@export var Y_LOOKAHEAD = 0.1

func _physics_process(delta: float) -> void:
	position.x = %player.velocity.x / 10 * X_LOOKAHEAD
	position.y = %player.velocity.y / 10 * Y_LOOKAHEAD
