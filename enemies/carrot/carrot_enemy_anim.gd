extends AnimatedSprite2D

func _process(delta: float) -> void:
	if get_parent().velocity.x < 0:
		scale.x = -1
	else:
		scale.x = 1
