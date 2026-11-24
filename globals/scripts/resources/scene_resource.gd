class_name SceneResource extends Resource

@export var texture: Texture
@export var map_scale: Vector2 = Vector2(1, 1)

func _init(_texture: Texture = null, _map_scale: Vector2 = Vector2(1, 1)) -> void:
	texture = _texture
	map_scale = _map_scale
