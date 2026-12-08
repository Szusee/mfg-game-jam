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
	
	while abs(%player.position.x - x) < 150:
		x = randf_range(X_MIN, X_MAX)
	
	enemy.global_position = Vector2(x, -1000)
	add_child(enemy)

func _physics_process(delta: float) -> void:
	if get_child_count() < TARGET_ENEMY_COUNT:
		spawn_new_enemy()
