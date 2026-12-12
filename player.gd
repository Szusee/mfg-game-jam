class_name Player extends CharacterBody2D
@onready var player_sprite: AnimatedSprite2D = $playerSprite
@onready var hitbox: Area2D = $hitbox
@onready var landing_particles: CPUParticles2D = $landingParticles
@onready var hurtbox: Area2D = $hurtbox
@onready var enemy_manager: Node2D = $"../enemyManager"
@onready var pause_menu: CanvasLayer = $"../LoseScreenLayer"
@onready var jumpParticles = $jumpParticles
@onready var bounce_particles: CPUParticles2D = $bounceParticles
@onready var dust_particles: CPUParticles2D = $dustParticles
@onready var dash_particles: CPUParticles2D = $dashParticles

@onready var dust_particles_left: CPUParticles2D = $dustParticlesLeft
@onready var dust_particles_right: CPUParticles2D = $dustParticlesRight

const WALLJUMP_PARTICLES2 = preload("res://effects/walljump_particles2.tscn")

@export_category("Horizontal")
@export var ACCELERATION: float = 10
@export var MAX_SPEED: float = 100
@export var FRICTION: float = 0.5

@export_category("Vertical")
@export var GRAVITY: float = 100
@export var JUMP_FORCE: float = 100
@export_range(0.0, 1.0) var JUMP_GRAV_MULT = 0.5

@export_category("Dashes")
@export var DASH_LOSS: float = 0.9
@export var DASH_JUMP_BUFFER: float = 0.05
@export var DASH_JUMP_SPEED: float = 100

@export_category("Walljumps")
@export var WALLJUMP_VERT_FORCE: float = 100
@export var WALLJUMP_HORIZ_FORCE: float = 100
@export var WALLJUMP_BOUNCE_MULT: float = 1.5

@export_category("Jump Timers")
@export var JUMP_COYOTE_TIME: float = 0.15
@export var JUMP_BUFFER_TIME: float = 0.15

@export_category("Walljump Timers")
@export var WALLJUMP_COYOTE_TIME: float = 0.15
@export var WALLJUMP_PRESERVE_SPEED_TIME: float = 0.15

@export_category("HP Stuff")
@export var INVINCIBILITY: float = 1
@export var HP: int = 3

@export_category("Attack Stuff")
@export var ATTACK_COOLDOWN: float = 0.2
@export var ATTACK_ACTIVE: float = 0.1
@export var POST_KILL_VLAUNCH: float = 150

@export_category("Cooking")
@export var COOKING_TIMER: float = 60

@onready var attackSlashLeft = $attackSlashLeft
@onready var attackSlashRight = $attackSlashRight
@onready var attackSlashDown = $attackSlashDown
@onready var atk: AudioStreamPlayer = $Atk
@onready var hit: AudioStreamPlayer = $Hit
@onready var run: AudioStreamPlayer = $Run
@onready var woosh: AudioStreamPlayer = $Woosh
@onready var boing: AudioStreamPlayer = $Boing

var attackDir = -1

# Called when the node enters the scene tree for the first time.a
func _ready() -> void:
	pass # Replace with function body.

var comboCounter: int = 0
var comboTrue: int = 0
	
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("move_up"):
		jumpbuffertime = JUMP_BUFFER_TIME
	
	movement_horiz(delta)
	movement_vert(delta)
	
	movement_walljumps(delta)
	movement_dash()
	
	dashCooldown -= delta
	
	%playerUI.DASH_REGENEREATED = 1 - dashCooldown / DASH_JUMP_BUFFER
	%playerUI.SPEED = velocity
	%playerUI.HP = HP
	%playerUI.TIMER = COOKING_TIMER
	
	move_and_slide()
	var magic: float
	if COOKING_TIMER <= 0:
		magic = 8
	else:
		magic = 2.0 - (exp(10.0/(-50.0 * COOKING_TIMER)))
	
	dashJumpTimer -= delta
	jumpbuffertime -= delta
	COOKING_TIMER -= delta / magic
	
	if COOKING_TIMER <= 0.0 || HP <= 0:
		COOKING_TIMER = 0.0
		%playerUI.visible = false
		pause_menu.visible = true
		pause_menu.get_child(0).change_soups_text(%cauldron.completed_recipes)
		self.get_tree().paused = true
	
	if comboCounter >= 3 && HP < 3:
		comboCounter -= 3
		HP += 1
		splash("HP +1")
		
	handle_hitbox(delta)
	handle_attack(delta)

var dashCooldown: float = 0.0
var dashJumpTimer: float = 0.0
var dashDir = 1

func movement_dash() -> void:
	var justDashed: bool = false
	
	if(dashCooldown < 0 && Input.is_action_just_pressed("move_dash")):
		dashDir = sign(Input.get_axis("move_left", "move_right"))
		
		if dashDir != 0:
			woosh.pitch_scale = randf_range(0.7, 1.2)
			woosh.play()
			move_and_collide(Vector2(dashDir, 0) * 50)
			if sign(velocity.x) != dashDir:
				velocity.x = -DASH_LOSS * velocity.x
			else:
				velocity.x += dashDir * 50
			dashCooldown = 9999
			justDashed = true
			
			dash_particles.scale.x = dashDir
			#dash_particles.position.x = 25 * dashDir
			
			dashJumpTimer = DASH_JUMP_BUFFER
	
	if(is_on_floor() && !justDashed):
		dashCooldown = min(dashCooldown, DASH_JUMP_BUFFER)
		
	dash_particles.emitting = dashJumpTimer > 0.05

func movement_horiz(delta: float) -> void:
	var xinput: float = Input.get_axis("move_left", "move_right")
	
	if abs(xinput) < 0.1:
		velocity.x *= 0.9
		if !player_sprite.is_playing() || player_sprite.animation != "idle":
			player_sprite.play("idle")
	else:
		# xaccel cant push velocity over cap
		var xvelold = velocity.x
	
		if is_on_floor() and abs(xinput) > 0.5 and !run.playing:
			run.pitch_scale = randf_range(0.7, 1.2)
			run.play()
		if abs(xvelold) <= MAX_SPEED or (sign(velocity.x) != sign(xinput) and sign(xinput) != 0):
			velocity.x += xinput * ACCELERATION
			velocity.x = clamp(velocity.x, -MAX_SPEED, MAX_SPEED)
		elif is_on_floor():
			velocity.x -= FRICTION * GRAVITY * delta * sign(velocity.x)
		
		if !player_sprite.is_playing() || player_sprite.animation != "walk":
			player_sprite.play("walk")
	
	dust_particles.emitting = is_on_floor() and abs(velocity.x) > 225
	
	player_sprite.flip_h = true if sign(velocity.x) < 0 else false;
	
		

var jumpstate: bool = true

var floortime: float = 0.0
var jumpbuffertime: float = 0.0
var onFloorPrev: bool = true

func movement_vert(delta: float) -> void:
	if is_on_floor():
		comboCounter = 0
		comboTrue = 0
		floortime = JUMP_COYOTE_TIME
		jumpstate = false
		if !onFloorPrev:
			landing_particles.emitting = true
	else:
		velocity.y += GRAVITY * (JUMP_GRAV_MULT if jumpstate else 1.0)
	
	if velocity.y > 0:
		jumpstate = false
	
	if floortime > 0 and jumpbuffertime > 0:
		woosh.pitch_scale = randf_range(0.8, 1.2)
		woosh.play()
		if dashJumpTimer > 0:
			velocity.x = DASH_JUMP_SPEED * dashDir
			dashCooldown = DASH_JUMP_BUFFER
		
		floortime = -1
		jumpbuffertime = -1
		jumpstate = true
		velocity.y = -JUMP_FORCE
		
		jumpParticles.emitting = true
	
	if jumpstate:
		if !Input.is_action_pressed("move_up"):
			jumpstate = false
			
	floortime -= delta
	onFloorPrev = is_on_floor()
	
var storedWallSpeed: float = 0
var storedWallSpeedTime: float = 0

var wallTime: float = 0
var wallDir: float = 0
	
func movement_walljumps(delta: float):
	if is_on_wall_only():
		wallTime = WALLJUMP_COYOTE_TIME
		wallDir = sign(get_wall_normal().x)
		if sign(Input.get_axis("move_left", "move_right")) == -wallDir:
			velocity.y = min(100, velocity.y)
			if wallDir == -1:
				dust_particles_left.emitting = false
				dust_particles_right.emitting = true
			else:
				dust_particles_left.emitting = true
				dust_particles_right.emitting = false
	else:
		dust_particles_left.emitting = false
		dust_particles_right.emitting = false
		storedWallSpeed = velocity.x
		storedWallSpeedTime = WALLJUMP_PRESERVE_SPEED_TIME
	
	if jumpbuffertime > 0 and wallTime > 0:
		woosh.pitch_scale = randf_range(0.8, 1.2)
		woosh.play()
		var speed = storedWallSpeed if storedWallSpeedTime > 0 else 0.0
			
		velocity.x = wallDir * max(speed * WALLJUMP_BOUNCE_MULT, WALLJUMP_HORIZ_FORCE)
		velocity.y = min(velocity.y, -WALLJUMP_VERT_FORCE)
		jumpstate = true
		
		dashCooldown = min(DASH_JUMP_BUFFER, dashCooldown)
		
		var inst = WALLJUMP_PARTICLES2.instantiate()
		inst.position.x = -8 * wallDir
		inst.scale.x = wallDir
		add_child(inst)
		
		jumpbuffertime = -1
		storedWallSpeedTime = -1
		wallTime = -1
				
	storedWallSpeedTime -= delta
	wallTime -= delta

var invincibilityTime: float = 0.0

func handle_hitbox(delta: float) -> void:
	if invincibilityTime > 0.0:
		var dmgflash = invincibilityTime / INVINCIBILITY / 4
		var alpha = 1.0 if Time.get_ticks_msec() % 50 > 25 else 0.0
		player_sprite.modulate = Color(1, 1 - dmgflash, 1 - dmgflash, alpha)
		invincibilityTime -= delta
	else:
		player_sprite.modulate = Color(1, 1, 1, 1)
		
	var overlapping_areas = hitbox.get_overlapping_areas()
	for area in overlapping_areas:
		if invincibilityTime <= 0.0:
			if area.is_in_group("hurtbox"):
				%camParent.Shake(0.2, 5.0)
				#HP -= 1
				hit.pitch_scale = randf_range(0.7, 1.2)
				hit.play()
				invincibilityTime = INVINCIBILITY
				if area.is_in_group("carrotlaunch"):
					velocity += Vector2.from_angle(area.global_rotation + PI / 2) * 400 + Vector2.UP * 200
		if area.is_in_group("healbox"):
			invincibilityTime = -1
			if HP != 3:
				splash("FULL HEAL!!!")
			HP = 3

var attack_cooldown: float = 0.0

var atkInputLeft: float = -1.0
var atkInputRight: float = -1.0
var atkInputDown: float = -1.0

func handle_attack(delta: float) -> void:
	attack_cooldown -= delta
	if attack_cooldown < ATTACK_COOLDOWN:
		attackSlashLeft.visible = false
		attackSlashRight.visible = false
		attackSlashDown.visible = false
		hurtbox.remove_from_group("player_hurtbox")
	if attack_cooldown < 0.0:
		if Input.is_action_just_pressed("attack_left"):
			atkInputLeft = 0.1
		if Input.is_action_just_pressed("attack_right"):
			atkInputRight = 0.1
		if Input.is_action_just_pressed("attack_down"):
			atkInputDown = 0.1
		
		var left = atkInputLeft > 0.0 
		if left:
			atkInputLeft = -1
		var right = atkInputRight > 0.0
		if right:
			atkInputRight = -1
		var down = atkInputDown > 0.0
		if down:
			atkInputDown = -1
		
		atkInputLeft -= delta
		atkInputRight -= delta
		atkInputDown -= delta
		
		if left:
			attackSlashLeft.visible = true
			attackSlashLeft.stop()
			attackSlashLeft.play("default", 1 / ATTACK_ACTIVE)
			attackDir = -1
		elif right:
			attackSlashRight.visible = true
			attackSlashLeft.stop()
			attackSlashRight.play("default", 1 / ATTACK_ACTIVE)
			attackDir = 1
		elif down:
			attackSlashDown.visible = true
			attackSlashDown.stop()
			attackSlashDown.play("default", 1 / ATTACK_ACTIVE)
			attackDir = 1
		
		if left or right:
			attack_cooldown = ATTACK_COOLDOWN + ATTACK_ACTIVE
			hurtbox.position.y = 0
			hurtbox.position.x = attackDir * 15
			hurtbox.rotation_degrees = 0
			atk.pitch_scale = randf_range(0.7, 1.2)
			atk.play()
			hurtbox.add_to_group("player_hurtbox")
		elif down:
			attack_cooldown = ATTACK_COOLDOWN + ATTACK_ACTIVE
			hurtbox.position.x = 0
			hurtbox.position.y = attackDir * 15
			hurtbox.rotation_degrees = 90
			velocity.y -= JUMP_FORCE
			atk.pitch_scale = randf_range(0.7, 1.2)
			atk.play()
			hurtbox.add_to_group("player_hurtbox")

func trigger_post_kill(_position: Vector2) -> void:
	dashCooldown = -1
	if not is_on_floor():
		comboTrue += 1
		comboCounter += 1
		if comboTrue > 2:
			splash("Combo x" + str(comboTrue))
		velocity.y = min(-POST_KILL_VLAUNCH, velocity.y)

func _on_bounce_body_entered(_body: Node2D) -> void:
	if floortime > 0.0:
		bounce_particles.position.x = sign(velocity.x) * 16
	else:
		bounce_particles.position.x = 0
	bounce_particles.emitting = true
	
	boing.pitch_scale = randf_range(0.7, 1.2)
	boing.play()
	
	jumpstate = true
	velocity.y = -650
	
func splash(text: String, _position: Vector2 = self.position, lifetime: float = 1.0) -> void:
	%splashManager.splash(text, _position, lifetime)
	
func pickup_ingredient(key: String, amount: int = 1) -> void:
	%cauldron.in_cauldron[key] = %cauldron.in_cauldron.get(key, 0) + amount * 10
