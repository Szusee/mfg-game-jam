extends CharacterBody2D

@export_category("Horizontal")
@export var ACCELERATION: float = 10
@export var MAX_SPEED: float = 100
@export var FRICTION: float = 0.5
@export var DASH_LOSS: float = 0.9
@export_category("Vertical")
@export var GRAVITY: float = 100
@export var JUMP_FORCE: float = 100
@export_range(0.0, 1.0) var JUMP_DIMINISH = 0.5

# Called when the node enters the scene tree for the first time.a
func _ready() -> void:
	pass # Replace with function body.
	
	
func _physics_process(delta: float) -> void:
	movement_horiz()
	movement_vert()
	movement_dash()
	
	%playerUI.CAN_DASH = canDash
	%playerUI.SPEED = velocity
	
	move_and_slide()

var canDash: bool = false

func movement_dash() -> void:
	var justDashed: bool = false
	
	if(canDash && Input.is_action_just_pressed("move_dash")):
		move_and_collide(Vector2(Input.get_axis("move_left", "move_right"), 0) * 50)
		if sign(velocity.x) != sign(Input.get_axis("move_left", "move_right")):
			velocity.x = -DASH_LOSS * velocity.x
		else:
			velocity.x += Input.get_axis("move_left", "move_right") * 50
		print("Dash")
		canDash = false
		justDashed = true
	
	if(is_on_floor() && !justDashed):
		canDash = true

func movement_horiz() -> void:
	var xinput: float = Input.get_axis("move_left", "move_right")
	
	if abs(xinput) < 0.1:
		velocity.x *= 0.9
	else:
		# xaccel cant push velocity over cap
		var xvelold = velocity.x
		
			
		if abs(xvelold) <= MAX_SPEED:
			velocity.x += xinput * ACCELERATION
			velocity.x = clamp(velocity.x, -MAX_SPEED, MAX_SPEED)
		elif is_on_floor():
			velocity.x -= FRICTION * GRAVITY * get_physics_process_delta_time() * sign(velocity.x)

var jumpstate: bool = true

func movement_vert() -> void:
	if velocity.y > 0:
		jumpstate = false
	
	if is_on_floor():
		jumpstate = false
		if Input.is_action_just_pressed("move_up"):
			jumpstate = true
			velocity.y = -JUMP_FORCE
	else:
		velocity.y += GRAVITY
	
	if jumpstate:
		if !Input.is_action_pressed("move_up"):
			jumpstate = false
			velocity.y *= JUMP_DIMINISH
