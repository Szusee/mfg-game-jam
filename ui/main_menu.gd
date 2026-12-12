extends Control

@onready var h_slider: HSlider = $MarginContainer/CenterContainer/VBoxContainer2/MarginContainer/VBoxContainer2/MarginContainer/HSlider

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

const MAIN = preload("uid://oyrq3xn4x7u1")

func _on_play_button_down() -> void:
	state.EnemyCountMultiplier = int(h_slider.value)
	get_tree().change_scene_to_packed(MAIN)


func _on_quit_button_down() -> void:
	get_tree().quit()
