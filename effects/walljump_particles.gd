extends CPUParticles2D

var lifeLeft: float = 1

func _ready() -> void:
	emitting = true

func _physics_process(delta: float) -> void:
	lifeLeft -= delta
	
	if lifeLeft <= 0.0:
		get_parent().remove_child(self)
