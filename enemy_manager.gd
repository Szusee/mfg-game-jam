extends Node2D

@export_category("Spawning")
@export var TARGET_ENEMY_COUNT: int = 5
@export var X_MIN: float = -2000
@export var X_MAX: float = 2000

@export_category("Enemies")
@export var LEEK_SCENE: PackedScene
@export var CARROT_SCENE: PackedScene

func get_rand_enemy() -> PackedScene:
	return CARROT_SCENE if randi_range(0, 1) else LEEK_SCENE

func spawn_new_enemy() -> void:
	var enemy = get_rand_enemy().instantiate()
	enemy.player = %player
	
	var x = %player.position.x
	
	while true:
		x = randf_range(X_MIN, X_MAX)
		
		# reroll positions "in view"
		if abs(%player.position.x - x) < 300:
			continue
			
		# reroll positions next to cauldron
		if abs(x) < 300:
			continue
		
		# chance to reroll positions if quite close to cauldron
		if abs(x) < 500 and randf() < 0.5:
			continue
			
		break
		
	enemy.global_position = Vector2(x, -1000)
	add_child(enemy)

func _physics_process(delta: float) -> void:
	if get_child_count() < TARGET_ENEMY_COUNT:
		spawn_new_enemy()
	
	for node in get_children():
		# not in view
		if node is Enemy:
			if node.stupidmode:
				if randf() <= 0.001:
					remove_child(node)
					break
			else:
				if abs(%player.position.x - node.position.x) > 500:
					remove_child(node)
					break
