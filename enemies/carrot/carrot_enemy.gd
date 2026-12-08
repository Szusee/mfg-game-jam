extends CharacterBody2D

@export var MOVE_SPEED = 20
@export var GRAVITY = 100

@export var JUMP_FORCE_MIN = 500
@export var JUMP_FORCE_MAX = 700

@export var JUMP_CHARGE_TIME = 1.0
@export var CHARGE_TIME = 1.0

@export var COOLDOWN = 1.0

@export var MAX_AIR_TIME = 2.5

@export var LAUNCH_FORCE = 500

@export var DEATH_FX: PackedScene

enum State { WALKING, JUMPSTART, JUMPING, CHARGING, SHOOTING }

var state = State.WALKING

var charge_time: float = 0
var jump_charge_time: float = 0
var cooldown: float = 0
var air_time: float = 0

var player: CharacterBody2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $hurtbox
@onready var hitbox: Area2D = $hitbox
@onready var particles = $particles
@onready var landingParticles = $landingParticles

func _physics_process(delta: float) -> void:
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
		State.JUMPING:
			velocity.y += GRAVITY
			if velocity.y > 0:
				animated_sprite_2d.play("charge", 1 / CHARGE_TIME)
				state = State.CHARGING
				charge_time = CHARGE_TIME
		State.CHARGING:
			velocity = Vector2()
			var targetrot = position.angle_to_point(player.position) - PI / 2
			rotation = lerp_angle(targetrot, 0.0, charge_time / CHARGE_TIME)
			if charge_time > 0:
				charge_time -= delta
			else:
				state = State.SHOOTING
				air_time = MAX_AIR_TIME
				animated_sprite_2d.play("airborne")
				velocity = (player.position - position).normalized() * LAUNCH_FORCE
				hurtbox.add_to_group("hurtbox")
				hurtbox.add_to_group("carrotlaunch")
		State.SHOOTING:
			air_time -= delta
			if is_on_ceiling() or is_on_wall() or is_on_floor() or air_time < 0:
				animated_sprite_2d.play("walk")
				state = State.WALKING
				cooldown = COOLDOWN
				hurtbox.remove_from_group("hurtbox")
				hurtbox.remove_from_group("carrotlaunch")
				landingParticles.emitting = true
	
	cooldown -= delta
	move_and_slide()
	handle_damage()
	
	if position.y > 3000:
		get_parent().remove_child(self)
	
func spawn_death_fx() -> void:
	var inst = DEATH_FX.instantiate()
	inst.global_position = global_position
	inst.global_rotation = global_rotation
	get_parent().add_child(inst)
	particles.reparent(inst)
	particles.emitting = false
	inst.init(player.position)
	
func handle_damage() -> void:
	var overlap = hitbox.get_overlapping_areas()
	if overlap.size() > 0:
		for area in overlap:
			if area.is_in_group("player_hurtbox"):
				player.CARROTS += 1
				player.trigger_post_kill(position)
				player.splash("+1 Carrot", position)
				spawn_death_fx()
				get_parent().remove_child(self)
