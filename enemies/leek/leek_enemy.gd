extends CharacterBody2D

var GRAVITY: float = 100
var MAX_SPEED: float = 250
var JUMP_POWER: float = 750
@onready var player: CharacterBody2D = %player
@onready var center: RayCast2D = $center

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = Vector2(randf_range(-100, 300), -randf_range(40, 100))
	pass # Replace with function body.

var target_pos: Vector2 = Vector2.ZERO

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	center.target_position = player.position - self.global_position
	center.force_raycast_update()
	if !center.is_colliding():
		target_pos = player.position
	var target_dir: Vector2 = (target_pos - self.global_position).normalized()
	self.velocity.x += target_dir.x * 100
	if(target_dir.y < -0.25) && is_on_floor():
		self.velocity.y -= JUMP_POWER
	velocity.x = clamp(velocity.x, -MAX_SPEED, MAX_SPEED)
	if !is_on_floor():
		self.velocity.y += GRAVITY
	move_and_slide()
	
	if position.y > 10000:
		get_parent().remove_child(self)
	
