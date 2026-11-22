### Authored by Dawn2Dusk
class_name Handout extends Resource

@export var texture: Texture ## What to show on the screen
@export var title: String ## Name for the DM (optional)

func _init(_texture: Texture, _title: String) -> void:
	texture = _texture
	title = _title
	return
