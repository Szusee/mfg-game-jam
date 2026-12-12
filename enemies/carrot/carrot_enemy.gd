extends Enemy

@export var MOVE_SPEED = 20
@export var GRAVITY = 100

@export var JUMP_FORCE_MIN = 500
@export var JUMP_FORCE_MAX = 700

@export var JUMP_CHARGE_TIME = 1.0
@export var CHARGE_TIME = 1.0

@export var COOLDOWN = 1.0

@export var MAX_AIR_TIME = 2.5

@export var LAUNCH_FORCE = 500

enum State { WALKING, JUMPSTART, JUMPING, CHARGING, SHOOTING }

var state = State.WALKING

var charge_time: float = 0
var jump_charge_time: float = 0
var cooldown: float = 0
var air_time: float = 0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var particles = $particles
@onready var landingParticles = $landingParticles
@onready var rocket: AudioStreamPlayer = $Rocket
@onready var rocket_out: AudioStreamPlayer = $RocketOut
@onready var rocket_in: AudioStreamPlayer = $RocketIn

func enemy_update(delta: float) -> void:
	particles.emitting = state == State.SHOOTING
	
	match state:
		State.WALKING:
			if rotation != 0:
				while rotation < -2 * PI:
					rotation += 2 * PI
				while rotation > 2 * PI:
					rotation -= 2 * PI
				if rotation < 0:
					rotation = min(rotation + PI * 0.1, 0)
				if rotation > 0:
					rotation = max(rotation - PI * 0.1, 0)
			
			if is_on_floor():
				var dir = 1 if abs(position.x - player.position.x) < 222 else -1 
				velocity.x = sign(position.x - player.position.x) * MOVE_SPEED * dir
				velocity.y = 0.0
			else:
				velocity.x = 0.0
				velocity.y += GRAVITY 
				
			animated_sprite_2d.flip_h = sign(velocity.x) == -1
			
			if cooldown < 0 or abs(abs(position.x - player.position.x) - 222) < 5:
				animated_sprite_2d.play("jump", 1 / JUMP_CHARGE_TIME)
				animated_sprite_2d.flip_h = false
				state = State.JUMPSTART
				jump_charge_time = JUMP_CHARGE_TIME
				velocity.x = 0
				velocity.y = 0
		State.JUMPSTART:
			if jump_charge_time > 0:
				jump_charge_time -= delta
			else:
				animated_sprite_2d.play("airborne")
				state = State.JUMPING
				velocity.x = 0
				velocity.y = -randf_range(JUMP_FORCE_MIN, JUMP_FORCE_MAX)
				collision_mask &= ~2
		State.JUMPING:
			velocity.y += GRAVITY
			if velocity.y > 0:
				animated_sprite_2d.play("charge", 1 / CHARGE_TIME)
				state = State.CHARGING
				charge_time = CHARGE_TIME
				rocket_in.pitch_scale = randf_range(0.9, 1.1)
				rocket_in.play()
		State.CHARGING:
			var targetrot = position.angle_to_point(player.position)
			var t = charge_time / CHARGE_TIME
			rotation = lerp_angle(targetrot - PI / 2, 0.0, 0.0 if t == 0.0 else pow(2, 10 * t - 10))
			if charge_time > 0:
				velocity = Vector2()
				charge_time -= delta
				var c = 1 / (t * 0.5)
				animated_sprite_2d.modulate = Color(c, c, c, 1)
			else:
				state = State.SHOOTING
				air_time = MAX_AIR_TIME
				animated_sprite_2d.play("airborne")
				velocity = (player.position - position).normalized() * LAUNCH_FORCE
				hurtbox.add_to_group("hurtbox")
				hurtbox.add_to_group("carrotlaunch")
				rocket.pitch_scale = rocket_in.pitch_scale
				rocket.play()
		State.SHOOTING:
			air_time -= delta
			var c = 9999.0 if Time.get_ticks_msec() % 66 > 33 else 1.0
			animated_sprite_2d.modulate = Color(c, c, c, 1)
			if is_on_ceiling() or is_on_wall() or is_on_floor() or air_time < 0:
				animated_sprite_2d.play("walk")
				state = State.WALKING
				cooldown = COOLDOWN
				hurtbox.remove_from_group("hurtbox")
				hurtbox.remove_from_group("carrotlaunch")
				landingParticles.emitting = true
				animated_sprite_2d.modulate = Color.WHITE
				collision_mask |= 2
				rocket.stop()
				rocket_out.pitch_scale = rocket.pitch_scale
				rocket_out.play()
	
	cooldown -= delta
	move_and_slide()
	handle_damage()
	
func on_death(death_fx: Node2D) -> void:
	particles.emitting = true
	particles.reparent(death_fx)
	particles.emitting = false
	
