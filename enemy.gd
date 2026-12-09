class_name Enemy extends CharacterBody2D

@export var INGREDIENT_KEY: String = ""
@export var DEATH_FX: PackedScene

@onready var hurtbox: Area2D = $hurtbox
@onready var hitbox: Area2D = $hitbox

var player: Player

func spawn_death_fx() -> Node2D:
	var inst = DEATH_FX.instantiate()
	inst.global_position = global_position
	inst.global_rotation = global_rotation
	get_parent().add_child(inst)
	inst.init(player.position)
	return inst
	
func on_death(death_fx: Node2D) -> void:
	pass
	
func handle_damage() -> void:
	var overlap = hitbox.get_overlapping_areas()
	if overlap.size() > 0:
		for area in overlap:
			if area.is_in_group("player_hurtbox"):
				player.trigger_post_kill(position)
				player.splash("+1 " + INGREDIENT_KEY, position)
				player.pickup_ingredient(INGREDIENT_KEY)
				
				var death_fx = spawn_death_fx()
				on_death(death_fx)
				
				get_parent().remove_child(self)
