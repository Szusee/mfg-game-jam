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
		if abs(%player.position.x - x) < 150:
			continue
		
		# chance to reroll positions (higher if closer to center)
		if randf() < (1 - (x / max(abs(X_MIN), abs(X_MAX)))) * 0.5:
			continue
			
		break
		
	enemy.global_position = Vector2(x, -1000)
	add_child(enemy)

func _physics_process(delta: float) -> void:
	if get_child_count() < TARGET_ENEMY_COUNT:
		spawn_new_enemy()
	
	# sometimes remove a random enemy (if stuck or far away or sth idk)
	for node in get_children():
		# not in view
		if abs(node.position.x - %player.position.x) > 200:
			if randf() <= 0.001:
				remove_child(node)
				break
