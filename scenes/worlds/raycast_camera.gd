# Authored by Dawn2Dusk
# Deprecated (never finished, different solution found)

extends Camera3D

@export var camera_height: float = 20.0

@onready var raycast: RayCast3D = $MouseCast

var screen_size: Vector2i
var screen_origin: Vector2
var floating_length: float = 20.0
var mouse_loc: Vector2

func _ready() -> void:
	raycast.target_position.z = camera_height
