extends Node2D

@export var recipes: Array[Dictionary] = []
@export var unlocked_food: Array[String] = []
@export var in_cauldron: Dictionary[String, int] = {}

@onready var collection: Area2D = $collection

func generate_recipe() -> void:
	if unlocked_food.size() == 1:
		recipes.append({unlocked_food[0]: randi_range(1, 15)})
	elif unlocked_food.size() == 2:
		recipes.append({
			unlocked_food[0]: randi_range(1, 15),
			unlocked_food[1]: randi_range(1, 15)
			})
	else:
		var idx1 = randi_range(0, unlocked_food.size() - 1)
		var idx2 = randi_range(0, unlocked_food.size() - 1)
		var idx3 = randi_range(0, unlocked_food.size() - 1)
		var limit: int = 0
		while idx2 == idx1 && limit < 100:
			idx2 = randi_range(0, unlocked_food.size() - 1)
			limit += 1
		if limit > 100:
			idx2 = (idx1 + 1) % unlocked_food.size()
		limit = 0
		while (idx3 == idx1 || idx3 == idx2) && limit < 100:
			idx3 = randi_range(0, unlocked_food.size() - 1)
			limit += 1
		if limit > 100:
			idx3 = (idx1 + 2) % unlocked_food.size()
			if idx2 == idx3:
				idx2 = (idx1 + 1) % unlocked_food.size()
		recipes.append({
			unlocked_food[idx1]: randi_range(1, 15),
			unlocked_food[idx2]: randi_range(1, 15),
			unlocked_food[idx3]: randi_range(1, 15)
			})

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(3):
		generate_recipe()
	print(recipes)

func handle_collection() -> void:
	if "Leek" in unlocked_food:
		in_cauldron["Leek"] = in_cauldron.get("Leek", 0) + %player.LEEKS
		in_cauldron["Carrot"] = in_cauldron.get("Carrot", 0) + %player.CARROTS
		%player.LEEKS = 0
		%player.CARROTS = 0
	
	for recipe in recipes:
		var completeRecipe = true
		for ingredient in recipe.keys():
			if in_cauldron.get(ingredient, 0) < recipe[ingredient]:
				completeRecipe = false
		if completeRecipe:
			%splashManager.delay_splash("Completed Recipe!", 0.2)
			var delay = 0.2
			for ingredient in recipe.keys():
				delay += 0.2
				%splashManager.delay_splash("-" + str(recipe[ingredient]) + " " + ingredient, delay)
				in_cauldron[ingredient] -= recipe[ingredient]
				recipes.erase(recipe)
			generate_recipe()
			%player.COOKING_TIMER += 15
			break
	%playerUI.RECIPES = recipes
	%playerUI.COLLECTED = in_cauldron

func _physics_process(_delta: float) -> void:
	var areas = collection.get_overlapping_areas()
	for area in areas:
		if !area.is_in_group("player_hitbox"):
			continue
		
		# player in collection area
		handle_collection()
