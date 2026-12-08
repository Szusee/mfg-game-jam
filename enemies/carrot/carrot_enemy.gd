extends CharacterBody2D

@export var MOVE_SPEED = 20
@export var GRAVITY = 100

@export var ACTIVATION_DISTANCE = 100

@export var JUMP_FORCE_MIN = 500
@export var JUMP_FORCE_MAX = 700

@export var CHARGE_TIME = 1.0

@export var COOLDOWN = 1.0

@export var LAUNCH_FORCE = 500

enum State { WALKING, JUMPING, CHARGING, SHOOTING }

var state = State.WALKING

var charge_time: float = 0
var cooldown: float = 0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $hurtbox

func _physics_process(delta: float) -> void:
	match state:
		State.WALKING:
			velocity.x = sign(position.x - %player.position.x) * MOVE_SPEED
			velocity.y = 0.0 if is_on_floor() else velocity.y + GRAVITY 
			
			if cooldown < 0:
				if abs(position.x - %player.position.x) > ACTIVATION_DISTANCE:
					state = State.JUMPING
					velocity.x = 0
					velocity.y = -randf_range(JUMP_FORCE_MIN, JUMP_FORCE_MAX)
		State.JUMPING:
			velocity.y += GRAVITY
			if velocity.y > 0:
				state = State.CHARGING
				charge_time = CHARGE_TIME
		State.CHARGING:
			velocity = Vector2()
			if charge_time > 0:
				charge_time -= delta
			else:
				state = State.SHOOTING
				velocity = (%player.position - position).normalized() * LAUNCH_FORCE
				print(rotation_degrees)
				hurtbox.add_to_group("hurtbox")
		State.SHOOTING:
			if is_on_ceiling() or is_on_wall() or is_on_floor():
				state = State.WALKING
				cooldown = COOLDOWN
				hurtbox.remove_from_group("hurtbox")
	
	cooldown -= delta
	
	animated_sprite_2d.flip_h = false if(sign(velocity.x) < -1) else true
	
	move_and_slide()
