### Authored by Dawn2Dusk
class_name SceneManager extends Node

const MAP_FACTOR: float = 2000

@export var map_sprite: Map
@export var world_light: DirectionalLight3D
@export var scenes: Array[Scene]
@export var active_scene: int = 0
@export var light_toggle: bool = false
@export var map_scene: PackedScene
var local_scene: int = 0
var global_lock: bool = false
var created_scenes: Array[Scene]

## Connects signals
func _ready() -> void:
	print("Scene manager instanced")
	Lobby.connect("player_connected", resync)
	AssetLoader.connect("assets_imported", create_new_maps)

## Ensures all players have proper scene active on join
func resync(_peer_id, _player_info):
	await get_tree().create_timer(0.1).timeout
	if multiplayer.is_server():
		print("Resyncing the scene")
		change_scene.rpc(active_scene)
		toggle_map_light.rpc(light_toggle)

@rpc("any_peer","call_local","reliable") ## Swap to another scene
func change_scene(index: int, replicate: bool = true):
	if scenes.size() == 0: 
		print("No scenes, returning")
		return # No saved scenes
	
	## Swap scenes
	print("Changing the scene to ", index)
	var local_temp: int = local_scene # What is currently loaded for self
	var active_temp: int = active_scene # What is currently loaded for all
	
	if replicate: # Switch for DM only swapping
		## Swap scene for everyone
		active_scene = index if index < scenes.size() else 0 # Check for index
		local_scene = active_scene
		scenes[local_temp].disable() # Disables current scene (useful for when DM is in another scene)
		scenes[active_temp].disable() # Double check that all scenes are disabled
		scenes[active_scene].enable() # Enables new scene
		change_map_texture.rpc(active_scene)
	else:
		## Swap scene for DM
		local_scene = index if index < scenes.size() else 0 # Check for index
		scenes[local_temp].disable(false) # Disables current scene (useful for when DM is in another scene)
		scenes[active_temp].disable(false) # Double check that all scenes are disabled
		scenes[local_scene].enable(false) # Enables new scene
		change_map_texture(local_scene)

@rpc("any_peer","call_local","reliable") ## Update the map display
func change_map_texture(index: int):
	#map_sprite.material_override.set_shader_parameter("sprite", scenes[index].map)
	map_sprite.update_map(scenes[index].map, scenes[index].map_size)

## Detects inputs: filters by hotkeys (set in Project/Project Settings/Input Map)
## Switchboard for changing the scene
func _input(_event: InputEvent) -> void:
	if Globals.is_dm and !Globals.in_menu:
		if Input.is_action_just_pressed("num"):
			## Replicated scene change
			if Input.is_action_pressed("shift"):
				if Input.is_physical_key_pressed(KEY_0):
					change_scene(0)
				elif Input.is_physical_key_pressed(KEY_1):
					change_scene(1)
				elif Input.is_physical_key_pressed(KEY_2):
					change_scene(2)
				elif Input.is_physical_key_pressed(KEY_3):
					change_scene(3)
				elif Input.is_physical_key_pressed(KEY_4):
					change_scene(4)
				elif Input.is_physical_key_pressed(KEY_5):
					change_scene(5)
				elif Input.is_physical_key_pressed(KEY_6):
					change_scene(6)
				elif Input.is_physical_key_pressed(KEY_7):
					change_scene(7)
				elif Input.is_physical_key_pressed(KEY_8):
					change_scene(8)
				elif Input.is_physical_key_pressed(KEY_9):
					change_scene(9)
			
			## DM only scene change
			elif !Input.is_action_pressed("alt") and !Input.is_action_pressed("control"):
				print("Host pressed alt")
				if Input.is_physical_key_pressed(KEY_0):
					change_scene(0, false)
				elif Input.is_physical_key_pressed(KEY_1):
					change_scene(1, false)
				elif Input.is_physical_key_pressed(KEY_2):
					change_scene(2, false)
				elif Input.is_physical_key_pressed(KEY_3):
					change_scene(3, false)
				elif Input.is_physical_key_pressed(KEY_4):
					change_scene(4, false)
				elif Input.is_physical_key_pressed(KEY_5):
					change_scene(5, false)
				elif Input.is_physical_key_pressed(KEY_6):
					change_scene(6, false)
				elif Input.is_physical_key_pressed(KEY_7):
					change_scene(7, false)
				elif Input.is_physical_key_pressed(KEY_8):
					change_scene(8, false)
				elif Input.is_physical_key_pressed(KEY_9):
					change_scene(9, false)
		
		elif Input.is_action_just_pressed("light"):
			print("Show light")
			if Input.is_action_pressed("control"): 
				toggle_map_light.rpc(!world_light.visible)
			else:
				world_light.visible = !world_light.visible
		
		elif Input.is_action_just_pressed("lock") and Input.is_action_pressed("shift"):
			global_lock = !global_lock
			print("Setting lock to ", global_lock)
			for token: Token2D in get_tree().get_nodes_in_group("Token"):
				token.toggle_lock.rpc(global_lock)

@rpc("any_peer", "call_local", "reliable") ## Sets whether the scene light is active
func toggle_map_light(toggle: bool):
	if world_light:
		world_light.visible = toggle
		light_toggle = toggle

## Puts a new token into the current scene
func add_token(token: Token):
	scenes[local_scene].assigned_tokens.append(token)
	print("Added token ", token, " to scene ", scenes[local_scene])

## Check if local and active scenes align
func local_is_active() -> bool:
	return local_scene == active_scene

## Make new scenes once assets have been imported
func create_new_maps():
	if created_scenes.size() > 0:
		print("Clearing existing maps.")
		clear_imported_maps()
	
	if !AssetLoader.asset_manifest.get("maps"): 
		print("No maps were imported.")
		return
	
	print("Instancing new maps.")
	for map in AssetLoader.active_maps:
		var map_scale := Vector2((map.get_width()/MAP_FACTOR), (map.get_height()/MAP_FACTOR))
		var new_scene: Scene = map_scene.instantiate()
		new_scene.map = map
		new_scene.map_size = map_scale
		print("New scene made: ", new_scene, " | Scale: ", map_scale)
		created_scenes.append(new_scene)
		scenes.append(new_scene)
		self.call_deferred("add_child", new_scene, true)
	
	return

## Deletes all maps that were created from imported assets
func clear_imported_maps():
	change_scene(0)
	
	for scene in created_scenes:
		scenes.erase(scene)
		scene.queue_free()
	
	created_scenes.clear()
	return
