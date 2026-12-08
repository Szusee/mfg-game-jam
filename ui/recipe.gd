extends Control

@export var ingredient_counts: Dictionary[String, int] = {}
@export var ingredient_targets: Array[int] = []
@export var ingredient_names: Array[String] = []

@onready var label0: Label = $CenterContainer/VBoxContainer/ingredient0/Label
@onready var label1: Label = $CenterContainer/VBoxContainer/ingredient1/Label
@onready var label2: Label = $CenterContainer/VBoxContainer/ingredient2/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ingredient_names.size() > 0:
		label0.text = ingredient_names[0] + " " + str(ingredient_counts.get(ingredient_names[0], 0)) + "/" + str(ingredient_targets[0])
	else:
		label0.text = ""
	if ingredient_names.size() > 1:
		label1.text = ingredient_names[1] + " " + str(ingredient_counts.get(ingredient_names[1], 0)) + "/" + str(ingredient_targets[1])
	else:
		label1.text = ""
	if ingredient_names.size() > 2:
		label2.text = ingredient_names[2] + " " + str(ingredient_counts.get(ingredient_names[2], 0)) + "/" + str(ingredient_targets[2])
	else:
		label2.text = ""
