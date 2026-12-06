extends CharacterBody2D

var GRAVITY: float = 100
var MAX_SPEED: float = 250
var JUMP_POWER: float = 750
var ATTACK_COOLDOWN: float = 1

@onready var player: CharacterBody2D = %player
@onready var center: RayCast2D = $center
@onready var hurtbox: Area2D = $hurtbox


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = Vector2(randf_range(-100, 300), -randf_range(40, 100))
	pass # Replace with function body.

var target_pos: Vector2 = Vector2.ZERO
var attack_timer: float = ATTACK_COOLDOWN

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	attack_timer -= delta
	center.target_position = player.position - self.global_position
	center.force_raycast_update()
	if !center.is_colliding():
		target_pos = player.position
	
	if(hurtbox == null):
		print("null hurtbox")
		return
	if(attack_timer > 0 && attack_timer < ATTACK_COOLDOWN && hurtbox.is_in_group("hurtbox")):
		hurtbox.remove_from_group("hurtbox")
	if(player.position - self.global_position).length_squared() < 100 && attack_timer <= 0.0:
		hurtbox.add_to_group("hurtbox")
		attack_timer = ATTACK_COOLDOWN
		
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
