extends Control

@export var CAN_DASH: bool = false
@export var SPEED: Vector2 = Vector2.ZERO
@onready var dash_status: ProgressBar = $MarginContainer/ProgressBar
@onready var speed: Label = $speed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if CAN_DASH:
		dash_status.value = 100
	else:
		dash_status.value = 0
	
	speed.text = str(SPEED.length()) + "px/s"
