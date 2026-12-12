extends Node2D

@export var SPLASH_SCENE: PackedScene

var totally_arbitrary_vector: Vector2 = Vector2(82456235, 1294280340)

func splash(text: String, _position: Vector2 = %player.position, lifetime: float = 1.0, scale = 1.0, volume: float = -INF) -> void:
	var inst = SPLASH_SCENE.instantiate()
	inst.position = _position
	inst.SPLASH_SCALE = 2**(scale - 12 / 12.0)
	inst.SPLASH_VOLUME = volume
	inst.init(text, lifetime)
	add_child(inst)

func delay_splash(text: String, delay: float = 1.0, _position: Vector2 = Vector2(6767, 6767), lifetime: float = 1.0, volume: float = -INF) -> void:
	await get_tree().create_timer(delay).timeout
	if _position == Vector2(6767, 6767):
		_position = %player.position
	splash(text, _position, lifetime, delay, volume)
