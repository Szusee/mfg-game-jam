extends Control

@export var CAN_DASH: bool = false
@export var SPEED: Vector2 = Vector2.ZERO
@export var HP: int = 3
@export var LEEKS: int = 0
@export var TIMER: float = 0
@export var RECIPES: Array[Dictionary] = []
@export var COLLECTED: Dictionary[String, int] = {}

@onready var dash_status: ProgressBar = $MarginContainer/VBoxContainer/MarginContainer/ProgressBar
@onready var speed: Label = $MarginContainer/VBoxContainer/speed
@onready var hp_1: TextureRect = $MarginContainer/VBoxContainer/MarginContainer2/GridContainer/hp1
@onready var hp_2: TextureRect = $MarginContainer/VBoxContainer/MarginContainer2/GridContainer/hp2
@onready var hp_3: TextureRect = $MarginContainer/VBoxContainer/MarginContainer2/GridContainer/hp3
@onready var leek_label: Label = $MarginContainer/VBoxContainer/HBoxContainer/leekLabel
@onready var timer_label: Label = $CenterContainer/timer_label
@onready var audio_stream_player: AudioStreamPlayer = $CenterContainer/timer_label/AudioStreamPlayer
@onready var recipes_container: HBoxContainer = $MarginContainer/VBoxContainer/recipesContainer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if CAN_DASH:
		dash_status.value = 100
	else:
		dash_status.value = 0
	match HP:
		3:
			hp_1.visible = true
			hp_2.visible = true
			hp_3.visible = true
		2:
			hp_1.visible = true
			hp_2.visible = true
			hp_3.visible = false
		1:
			hp_1.visible = true
			hp_2.visible = false
			hp_3.visible = false
		0:
			hp_1.visible = false
			hp_2.visible = false
			hp_3.visible = false
	speed.text = str(SPEED.length()) + "px/s"
	leek_label.text = str(LEEKS) + " Leeks"
	
	var seconds = int(fmod(TIMER, 60))
	var minutes = int(TIMER / 60)
	var ms = int(fmod(TIMER, 1) * 1000)
	
	if seconds < 10:
		timer_label.text = str(minutes) + ":0" + str(seconds)
	else:
		timer_label.text = str(minutes) + ":" + str(seconds)
		
	if ms > 99:
		timer_label.text += "."+ str(ms)
	elif ms >= 9:
		timer_label.text += ".0" + str(ms)
	else:
		timer_label.text += ".00" + str(ms)
		
	if TIMER < 5 && !audio_stream_player.playing:
		audio_stream_player.play()
	elif TIMER >= 5:
		audio_stream_player.stop()
		
	var timer_scale = clampf(lerpf(1, 5, (5 - TIMER) / 5), 1, 5)
	audio_stream_player.volume_linear = clampf((5 - TIMER) / 5, 0, 1)
	timer_label.add_theme_font_size_override("font_size", timer_scale * 32)
	var red = Color(0.659, 0.0, 0.0, 1.0)
	var white = Color(1.0, 1.0, 1.0, 1.0)
	var percent = clampf((10 - TIMER) / 5, 0, 1)
	var timer_color = white.lerp(red, percent)
	
	timer_label.add_theme_color_override("font_color", timer_color)
	
	var idx: int = 0
	for c in recipes_container.get_children():
		c.ingredient_names.clear()
		c.ingredient_targets.clear()
		c.ingredient_counts.clear()
		for k in RECIPES[idx].keys():
			c.ingredient_names.append(k)
			c.ingredient_targets.append(RECIPES[idx][k])
		for k in COLLECTED.keys():
			if k in c.ingredient_names:
				c.ingredient_counts[k] = COLLECTED[k]
		idx+=1
