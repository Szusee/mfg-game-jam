extends Node2D

@export var VELOCITY = -10
@export var GRAVITY = 10
@export var SPLASH_SCALE = 1.0
@export var SPLASH_VOLUME = 0.0
@onready var splash: AudioStreamPlayer = $textParent/Splash

var label: Label = null

var lifetime = 0.0
var max_lifetime = 0.0
var velocity = 0.0

func _ready() -> void:
	velocity = VELOCITY
	splash.volume_db = SPLASH_VOLUME
	splash.pitch_scale = SPLASH_SCALE
	splash.play()

func init(text: String, t: float) -> void:
	label = $textParent/label
	label.set_text(text)
	lifetime = t
	max_lifetime = t
	
func _process(delta: float) -> void:
	lifetime -= delta
	
	label.modulate = Color(1, 1, 1, sqrt(clamp(lifetime / max_lifetime, 0, 1)))
	
	if lifetime < 0.0:
		get_parent().remove_child(self)
		
	position.y += VELOCITY * delta
	VELOCITY += GRAVITY * delta
	
