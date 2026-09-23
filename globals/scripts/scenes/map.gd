### Authored by Dawn2Dusk
class_name Map extends MeshInstance3D

const SIZE_SCALE: float = 10 # Multiplier for scale

## Updates the map by given details
func update_map(tex: Texture, new_size: Vector2):
	material_override.set_shader_parameter("sprite", tex)
	scale.x = new_size.x * SIZE_SCALE
	scale.z = new_size.y * SIZE_SCALE
	return
