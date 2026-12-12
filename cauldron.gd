extends Node2D

@export var recipes: Array[Dictionary] = []
@export var unlocked_food: Array[String] = []
@export var in_cauldron: Dictionary[String, int] = {}
@export var max_ingredient_count: int = 5
@export var min_ingredient_count: int = 1

@onready var collection: Area2D = $collection

var completed_recipes: int = 0

func generate_recipe() -> void:
	if unlocked_food.size() == 1:
		recipes.append({unlocked_food[0]: randi_range(min_ingredient_count, max_ingredient_count)})
	elif unlocked_food.size() == 2:
		recipes.append({
			unlocked_food[0]: randi_range(min_ingredient_count, max_ingredient_count),
			unlocked_food[1]: randi_range(min_ingredient_count, max_ingredient_count)
			})
	else:
		recipes.append({
			unlocked_food[0]: randi_range(min_ingredient_count, max_ingredient_count),
			unlocked_food[1]: randi_range(min_ingredient_count, max_ingredient_count),
			unlocked_food[2]: randi_range(min_ingredient_count, max_ingredient_count)
			})

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(3):
		generate_recipe()
	print(recipes)
	%playerUI.RECIPES = recipes
	
var splash_timer: float = 0

func handle_collection() -> void:
	
	for recipe in recipes:
		var completeRecipe = true
		for ingredient in recipe.keys():
			if in_cauldron.get(ingredient, 0) < recipe[ingredient]:
				completeRecipe = false
		if completeRecipe:
			completed_recipes += 1
			%enemyManager.SOUP_OVERFLOW += 1
			%enemyManager.SOUP_OVERFLOW2 += 1
			splash_timer = max(splash_timer + 0.2, 0.2)
			%splashManager.delay_splash("Completed Recipe!", splash_timer, Vector2(6767,6767), 1.0, -20.0)
			
			for ingredient in recipe.keys():
				splash_timer += 0.2
				%splashManager.delay_splash("-" + str(recipe[ingredient]) + " " + ingredient, splash_timer, Vector2(6767,6767), 1.0, -20.0)
				in_cauldron[ingredient] -= recipe[ingredient]
			recipes.erase(recipe)
			generate_recipe()
			%player.COOKING_TIMER += 15
			break
	%playerUI.RECIPES = recipes
	%playerUI.COLLECTED = in_cauldron

func _physics_process(delta: float) -> void:
	splash_timer -= delta
	var areas = collection.get_overlapping_areas()
	for area in areas:
		if !area.is_in_group("player_hitbox"):
			continue
		# player in collection areaaaa
		handle_collection()
