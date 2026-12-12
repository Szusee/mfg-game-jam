extends Enemy
@export var GRAVITY: float = 100
@export var MAX_SPEED: float = 250
@export var JUMP_POWER: float = 750
@export var ATTACK_COOLDOWN: float = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
#const ONION_EXPODE = preload("uid://bky78bu5r7nb1")
const ONION_EXPODE = preload("res://enemies/onion/onion_explode_2.tscn")

var attack_timer: float = 99999
var exploded: bool = false

func enemy_update(delta: float) -> void:
	attack_timer -= delta
	if(hurtbox == null):
		print("null hurtbox")
		return
	if attack_timer <= 0 && sprite.animation != "explode":
		velocity = Vector2(0,0)
		sprite.play("explode")
	elif not sprite.is_playing() && not exploded:
		sprite.hide()
		hurtbox.add_to_group("hurtbox")
		var inst = ONION_EXPODE.instantiate()
		add_child(inst)
		#inst.emitting = true
		exploded = true
	if attack_timer < -2:
		get_parent().remove_child(self)
		return
	if(player.position - self.global_position).length() < 80 && attack_timer > 0:
		attack_timer = 0
	
	if attack_timer > 0:
		var target_dir: Vector2 = (player.position - self.global_position).normalized()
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
