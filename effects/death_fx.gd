extends RigidBody2D

@export var LAUNCH_FORCE = 500
@export var LIFETIME = 3.0

@onready var sprite = $sprite

var lifetime = 0.0

func init(player_pos: Vector2) -> void:
	apply_impulse((position - player_pos).normalized() * LAUNCH_FORCE)
	
	if player_pos.x < position.x:
		angular_velocity = randf_range(-20, -30)
	else:
		angular_velocity = randf_range(20, 30)

func _ready() -> void:
	lifetime = LIFETIME
	
func _process(delta: float) -> void:
	lifetime -= delta
	
	var alpha = clamp(lifetime / LIFETIME, 0, 1)
	sprite.modulate = Color(0.7, 0.7, 0.7, alpha)
	
	if lifetime < 0:
		get_parent().remove_child(self)
