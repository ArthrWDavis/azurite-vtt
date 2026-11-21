### Authored by Dawn2Dusk
class_name Scene extends Node3D

## Scene features
@export var map: Texture
@export var assigned_tokens: Array[Token]  ## Flaw: Tokens that are deleted are still in this array
@export var map_size: Vector2 = Vector2(1,1)

var scene_active: bool = false

## Constructor: Used to make a new map when reading in images
func _init(new_map: Image = null, new_map_size: Vector2 = Vector2(1, 1)):
	if map:
		map = ImageTexture.create_from_image(new_map)
	map_size = new_map_size


@rpc("any_peer","call_local","reliable") ## Activates this scene
func enable(replicate: bool = true):
	print(multiplayer.get_unique_id(), " is enabling the scene with tokens ", assigned_tokens)
	## Enables all assigned tokens
	for token: Token in assigned_tokens:
		if token: # If the token is valid
			if replicate: # Switch for DM swapping
				token.toggle_active.rpc(true)
			else:
				token.toggle_active(true)
	
	## Set the visibility of scene nodes
	if replicate: # Switch for DM swapping
		toggle_visible.rpc(true)
	else:
		show()
	
	scene_active = true

@rpc("any_peer","call_local","reliable") ## Deactivates this scene
func disable(replicate: bool = true):
	print(multiplayer.get_unique_id(), " is disabling the scene with tokens ", assigned_tokens)
	## Disables all assigned tokens
	for token: Token in assigned_tokens:
		if token: # If the token is valid
			if replicate: # Switch for DM swapping
				token.toggle_active.rpc(false)
			else:
				token.toggle_active(false)
	
	## Set scene node visibility
	if replicate: # Switch for DM swapping
		toggle_visible.rpc(false)
	else:
		hide()
	
	scene_active = false

@rpc("any_peer","call_local","reliable") ## Network call for visibility
func toggle_visible(toggle: bool):
	visible = toggle
