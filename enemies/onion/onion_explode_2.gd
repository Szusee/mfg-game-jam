extends Node

@export var LAUNCH_FORCE = 500
@export var LIFETIME = 3.0

@onready var sprite1: Sprite2D = $RigidBody2D/Sprite2D
@onready var sprite2: Sprite2D = $RigidBody2D2/Sprite2D
@onready var sprite3: Sprite2D = $RigidBody2D3/Sprite2D
@onready var sprite4: Sprite2D = $RigidBody2D4/Sprite2D

@onready var rigid_body_2d: RigidBody2D = $RigidBody2D
@onready var rigid_body_2d_2: RigidBody2D = $RigidBody2D2
@onready var rigid_body_2d_3: RigidBody2D = $RigidBody2D3
@onready var rigid_body_2d_4: RigidBody2D = $RigidBody2D4

var lifetime = 0.0

var emitting: bool = false

func _ready() -> void:
	lifetime = LIFETIME
	
	for rb in [rigid_body_2d, rigid_body_2d_2, rigid_body_2d_3, rigid_body_2d_4]:
		rb.apply_impulse(rb.position.normalized() * LAUNCH_FORCE)
		rb.angular_velocity = randf_range(-30, 30)
	
func _process(delta: float) -> void:
	for sprite in [sprite1, sprite2, sprite3, sprite4]:
		lifetime -= delta
		
		var alpha = clamp(lifetime / LIFETIME, 0, 1)
		sprite.modulate = Color(0.7, 0.7, 0.7, alpha)
		
	if lifetime < 0:
		get_parent().remove_child(self)
