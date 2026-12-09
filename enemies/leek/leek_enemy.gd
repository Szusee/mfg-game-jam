extends Enemy

@export var GRAVITY: float = 100
@export var MAX_SPEED: float = 250
@export var JUMP_POWER: float = 750
@export var ATTACK_COOLDOWN: float = 1

@onready var center: RayCast2D = $center
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var target_pos: Vector2 = Vector2.ZERO
var attack_timer: float = ATTACK_COOLDOWN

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
	if sign(self.velocity.x) < 0:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	if(target_dir.y < -0.25) && is_on_floor():
		self.velocity.y -= JUMP_POWER
	velocity.x = clamp(velocity.x, -MAX_SPEED, MAX_SPEED)
	if !is_on_floor():
		self.velocity.y += GRAVITY
	move_and_slide()
	
	handle_damage()
	
	if position.y > 10000:
		get_parent().remove_child(self)
