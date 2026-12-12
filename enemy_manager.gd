extends Node2D

@export_category("Spawning")
@export var TARGET_ENEMY_COUNT: int = 5
@export var X_MIN: float = -2000
@export var X_MAX: float = 2000
@export var UNLOCK_THRESHOLD: int = 5
@export var INCREASE_THRESHOLD: int = 3
@export var INCREASE_COUNT: int = 2 
@export var SOUP_OVERFLOW: int = 0
@export var SOUP_OVERFLOW2: int = 0
var unlockedEnemies: int = 1

@export_category("Enemies")
@export var ENEMY_SCENES: Array[PackedScene]
@export var ENEMY_NAMES: Array[String]

func _ready() -> void:
	TARGET_ENEMY_COUNT *= state.EnemyCountMultiplier
	if state.EnemyCountMultiplier == 11:
		INCREASE_THRESHOLD = 1
	elif state.EnemyCountMultiplier >= 5:
		INCREASE_THRESHOLD = 2

func get_rand_enemy() -> PackedScene:
	return ENEMY_SCENES[randi_range(0, unlockedEnemies - 1)]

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

func _physics_process(_delta: float) -> void:
	if get_child_count() < TARGET_ENEMY_COUNT:
		spawn_new_enemy()
	
	if SOUP_OVERFLOW >= UNLOCK_THRESHOLD && unlockedEnemies < ENEMY_NAMES.size():
		unlockedEnemies += 1
		SOUP_OVERFLOW -= UNLOCK_THRESHOLD
		%cauldron.unlocked_food.append(ENEMY_NAMES[unlockedEnemies - 1])
		
	if SOUP_OVERFLOW2 >= INCREASE_THRESHOLD:
		SOUP_OVERFLOW2 -= INCREASE_THRESHOLD
		%cauldron.min_ingredient_count += INCREASE_COUNT
		%cauldron.max_ingredient_count += INCREASE_COUNT
		TARGET_ENEMY_COUNT += 1
	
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
