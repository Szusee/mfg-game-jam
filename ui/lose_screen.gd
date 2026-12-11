extends Control

@export var BAD_TRESHOLD: int = 1
@export var MID_TRESHOLD: int = 5
@export var GOOD_TRESHOLD: int = 15
@export var SUPER_COOL_TRESHOLD: int = 45

@onready var maintext: Label = $panel/MarginContainer5/VBoxContainer/MarginContainer/maintext
@onready var soupstext: Label = $panel/MarginContainer5/VBoxContainer/MarginContainer2/soupstext


var messages_default: Array[String] = [
	"you sadly made no soups :c",
	"you made no soups\nsad",
	"this message only shows up if you made 0 soups\nand you kinda did that"
]
var messages_bad: Array[String] = [
	"but you made %s soups\ni could probably eat them all\ntry harder",
	"but you made %s soups\nyou could surely make more\n...\nright?",
	"but you made %s soups\ni guess"
]
var messages_mid: Array[String] = [
	"but you made %s soups\ncool",
	"but you made %s soups\nyeah",
	"but you made %s soups\nyou can make more\ni believe in you"
]
var messages_good: Array[String] = [
	"but you made %s soups\nthats like very cool",
	"but you made %s soups\nthats a lot of soup",
	"but you made %s soups\ni think you might like soup",
	"but you made %s soups\ni think you cooked\n...\nget it?"
]
var messages_super_cool: Array[String] = [
	"but you made %s soups!\nthats like more than the devs ever could\nyou should be proud",
	"but you made %s soups!\nyou now officially have the\ntrue soup enjoyer title",
	"but you made %s soups!\nhonesly i'm very impressed",
	"but you made %s soups!\nfor your outstanding performance\nyou get 5 years good luck"
]

func random_message(messages: Array[String], soups: int) -> String:
	var r = randi_range(0, len(messages) - 1)
	if messages[r].contains("%"):
		return messages[r] % soups
	return messages[r]

func change_soups_text(soups_amount: int) -> void:
	if soups_amount == 69:
		soupstext.text = "but you made 69 soups\nnice!" 
	elif soups_amount < 0:
		soupstext.text = "you made %s soups\nthats like negative\nthis shouldn't happen!" % soups_amount
	elif soups_amount >= SUPER_COOL_TRESHOLD:
		soupstext.text = random_message(messages_super_cool, soups_amount)
	elif soups_amount >= GOOD_TRESHOLD:
		soupstext.text = random_message(messages_good, soups_amount)
	elif soups_amount >= MID_TRESHOLD:
		soupstext.text = random_message(messages_mid, soups_amount)
	elif soups_amount >= BAD_TRESHOLD:
		soupstext.text = random_message(messages_bad, soups_amount)
	else:
		soupstext.text = random_message(messages_default, soups_amount)

func _on_main_menu_button_down() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")

func _on_restrart_button_down() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main.tscn")
