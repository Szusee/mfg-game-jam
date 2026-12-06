extends CharacterBody2D

@export var ACCELERATION: float = 10
@export var MAX_SPEED: float = 100
@export var GRAVITY: float = 100
@export var JUMP_FORCE: float = 100
@export_range(0.0, 1.0) var JUMP_DIMINISH = 0.5

# Called when the node enters the scene tree for the first time.a
func _ready() -> void:
	pass # Replace with function body.
	
	
func _physics_process(delta: float) -> void:
	movement_horiz()
	movement_vert()
	
	move_and_slide()
	
func movement_horiz() -> void:
	var xinput: float = Input.get_axis("move_left", "move_right")
	
	if abs(xinput) < 0.1:
		velocity.x *= 0.9
	else:
		# xaccel cant push velocity over cap
		var xvelold = velocity.x
		
		velocity.x += xinput * ACCELERATION
			
		if abs(xvelold) <= MAX_SPEED:
			velocity.x = clamp(velocity.x, -MAX_SPEED, MAX_SPEED)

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
