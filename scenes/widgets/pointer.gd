### Authored by Dawn2Dusk
class_name Pointer extends Node3D

@onready var sprite: MeshInstance3D = $Sprite

@export var player_owner: int
var trackpad: Trackpad
@export var pointer_color: Vector3i = Vector3i(0, 0, 0)


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	print("Pointer (", name, ") is ready for player ", multiplayer.get_unique_id())
	display()
	trackpad = get_tree().get_first_node_in_group("Trackpad")

@rpc("any_peer","call_local","reliable") ## Fills out the inital info (potentially larger than necessary)
func setup(new_owner: int, player_color: Vector3i):
	player_owner = new_owner
	pointer_color = player_color
	if player_owner == 0: 
		print("This token (", name, ") is unidentified by this player: ", multiplayer.get_unique_id())
		return
	print("Setting this pointer, ", name, ", to have owner ", new_owner, " for player ", multiplayer.get_unique_id(), ". Previously had owner ", get_multiplayer_authority())
	recolor.rpc()
	display()

@rpc("any_peer","call_local","reliable") ## Ensures this token is properly replicated
func resync():
	if player_owner != multiplayer.get_unique_id(): return
	print("Resyncing token ", name, " from player ", multiplayer.get_unique_id(), " to new owner: ", player_owner)
	$MultiplayerSynchronizer.public_visibility = true
	setup.rpc(player_owner, pointer_color)

@rpc("any_peer","call_local","reliable") ## Sets this to the new color
func recolor():
	sprite.material_override.set_shader_parameter("color", pointer_color)

## Set token to new location passed by trackpad
func relocate(new_loc: Vector3):
	position = Vector3(new_loc.x, position.y, new_loc.z)

## Detects inputs: filters by hotkeys (set in Project/Project Settings/Input Map)
## Toggles visibility and status as a trackpad listener
func _input(event: InputEvent) -> void:
	if multiplayer.get_unique_id() != player_owner or Globals.in_menu: return # Early out if not owner
	
	if event.is_action_pressed("point"):
		## Activate the laser pointer
		print("Showing pointer ", name, " from player ", multiplayer.get_unique_id())
		toggle_visibility.rpc(true)
		if trackpad:
			trackpad.connect("mouse", relocate)
			trackpad.add_listener()
		return
	elif event.is_action_released("point"):
		## Deactivate the laser pointer
		print("Hiding pointer ", name, " from player ", multiplayer.get_unique_id())
		toggle_visibility.rpc(false)
		if trackpad:
			trackpad.disconnect("mouse", relocate)
			trackpad.remove_listener()
		return

## DEBUG
func display():
	print(multiplayer.get_unique_id(), " printing info: \nName: ", name, "\nplayer_owner: ", player_owner, "\ncolor: ", pointer_color, "\nowner: ", get_multiplayer_authority())

## Toggle the token's visibility
@rpc("any_peer","call_local","reliable")
func toggle_visibility(toggle: bool):
	sprite.visible = toggle

## Replicated ownership declaration (might be unnecessary)
@rpc("any_peer","call_local","reliable")
func assign_owner(owner_id: int):
	set_multiplayer_authority(owner_id)
