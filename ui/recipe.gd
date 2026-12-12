extends Control

@export var ingredient_counts: Dictionary[String, int] = {}
@export var ingredient_targets: Array[int] = []
@export var ingredient_names: Array[String] = []

@onready var label0: Label = $CenterContainer/VBoxContainer/ingredient0/Label
@onready var label1: Label = $CenterContainer/VBoxContainer/ingredient1/Label
@onready var label2: Label = $CenterContainer/VBoxContainer/ingredient2/Label

@onready var texture_rect0: TextureRect = $CenterContainer/VBoxContainer/ingredient0/TextureRect
@onready var texture_rect1: TextureRect = $CenterContainer/VBoxContainer/ingredient1/TextureRect
@onready var texture_rect2: TextureRect = $CenterContainer/VBoxContainer/ingredient2/TextureRect

const CARROT_COUNTER = preload("uid://dpvi4e1uxfr6p")
const LEEK_COUNTER = preload("uid://ca3gjm88j7b1e")
const ONION_COUNTER = preload("uid://c1vk04t5gpng8")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func get_image(ingredient: String):
	match ingredient:
		"Leek": return LEEK_COUNTER
		"Carrot": return CARROT_COUNTER
		"Onion": return ONION_COUNTER

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if ingredient_names.size() > 0:
		texture_rect0.texture = get_image(ingredient_names[0])
		var a = ingredient_counts.get(ingredient_names[0], 0)
		var b = ingredient_targets[0]
		label0.text = str(a) + "/" + str(b)
		label0.modulate = Color.DARK_GREEN if a >= b else Color.BLACK
	else:
		texture_rect0.texture = null
		label0.text = ""
	if ingredient_names.size() > 1:
		texture_rect1.texture = get_image(ingredient_names[1])
		var a = ingredient_counts.get(ingredient_names[1], 0)
		var b = ingredient_targets[1]
		label1.text = str(a) + "/" + str(b)
		label1.modulate = Color.DARK_GREEN if a >= b else Color.BLACK
	else:
		texture_rect1.texture = null
		label1.text = ""
	if ingredient_names.size() > 2:
		texture_rect2.texture = get_image(ingredient_names[2])
		var a = ingredient_counts.get(ingredient_names[2], 0)
		var b = ingredient_targets[2]
		label2.text = str(a) + "/" + str(b)
		label2.modulate = Color.DARK_GREEN if a >= b else Color.BLACK
	else:
		texture_rect2.texture = null
		label2.text = ""
