### Authored by Dawn2Dusk
extends MultiplayerSpawner

@export var token_2d: PackedScene
@export var pointer: PackedScene
@export var controller: SceneManager
@export var players: Bank
var pointers: Array[Pointer]

func _ready() -> void:
	if !multiplayer.is_server(): return
	
	## Connect signals for pointers
	Lobby.connect("player_connected", make_pointer)
	Lobby.connect("player_disconnected", delete_pointer)
	
	## Debug
	print("My id is ", multiplayer.get_unique_id())
	print("Connected peers: ", multiplayer.get_peers())


## Creates a laser pointer every time a new user joins the server
func make_pointer(new_id: int, player_info):
	if !multiplayer.is_server(): return # Only run this on the server
	## Instantiate a new pointer
	print("Creating pointer for player ", new_id, " recognized by player ", multiplayer.get_unique_id())
	var new_pointer: Pointer = pointer.instantiate()
	new_pointer.name = str(new_id)
	
	## Fill in starting information
	new_pointer.player_owner = new_id
	new_pointer.position = Vector3(0.0, 0.0, 0.0)
	new_pointer.pointer_color = player_info.get("color")
	get_node(spawn_path).call_deferred("add_child", new_pointer, true)
	pointers.append(new_pointer)
	
	## Resync all pointers upon new joiner
	await get_tree().create_timer(0.1).timeout
	print(pointers)
	new_pointer.setup.rpc(new_id, player_info.get("color"))
	for point: Pointer in pointers:
		point.resync.rpc_id(point.player_owner)


## Deletes a pointer upon a player leaving the server
func delete_pointer(peer_id: int):
	var old_pointer: Pointer
	
	## Find the old pointer
	for point: Pointer in pointers:
		if point.player_owner == peer_id:
			old_pointer = point
			break
	
	## If valid, remove it from memory
	if old_pointer:
		pointers.erase(old_pointer)
		old_pointer.rpc("assign_owner", 1)
		old_pointer.queue_free()


## Detects inputs: filters by hotkeys (set in Project/Project Settings/Input Map)
func _input(_event: InputEvent) -> void:
	if Globals.in_menu or !Globals.is_dm: return
	if Input.is_action_just_pressed("create"):
		if Input.is_action_pressed("shift"):
			## SHIFT - Creates Player
			## Claimable by players, light on by default, uses res://assets/banks/tokens/player_tokens.tres
			print("Making a player")
			spawn_player(1)
		elif Input.is_action_pressed("control"):
			## CONTROL - Creates NPC
			## Not claimable, light off by default, uses res://assets/banks/tokens/npc_tokens.tres
			print("Making an NPC")
			spawn_npc(false)
		elif Input.is_action_pressed("alt"):
			## ALT - Creates light
			## Not claimable, light on by default, uses res://assets/banks/tokens/npc_tokens.tres
			print("Making a light")
			spawn_npc(true)
		elif Input.is_action_pressed("lock"):
			## G (key) - Creates all players
			## Uses res://assets/banks/tokens/npc_tokens.tres to summon players
			print("Spawning all players")
			if !players: return
			for i in range(players.items.size()):
				spawn_player(1, i)


## Spawns a player token: Uses Player Token Bank and can be claimed by players on the server
func spawn_player(id: int, index: int = 0) -> void:
	print("Spawning player for id ", id)
	
	## Spawns token and fills information
	var auto_token: Node = token_2d.instantiate()
	auto_token.player_owner = id
	auto_token.position = Vector3(randf_range(-5,5), 0.6, randf_range(-5,5))
	auto_token.name = str("token_", id, "_") # Naming: "token_{ID}_{#}" where ID = authority ID and # = copy number
	auto_token.hidden = !controller.local_is_active() # Allows DM to spawn tokens in non-active scenes
	auto_token.token_index = index # Override for group spawning
	
	## Replicate the token and prepare clone function
	get_node(spawn_path).call_deferred("add_child", auto_token, true)
	if controller: controller.add_token(auto_token) # Assigns this token to the currently loaded scene
	auto_token.connect("clone", clone_token)

## Spawns an NPC token: Uses NPC Token Bank and cannot be claimed. Light off by default
func spawn_npc(marker: bool) -> void:
	print("Spawning an npc")
	
	## Spawns token and fills information
	var auto_token: Node = token_2d.instantiate()
	auto_token.player_owner = 1
	auto_token.is_player = false
	auto_token.marker = marker # Switches this token to be a light, not an NPC
	auto_token.position = Vector3(randf_range(-5,5), 0.6, randf_range(-5,5))
	auto_token.name = str("NPC_1_") # Naming: "NPC_1_{#}" where # = copies
	auto_token.hidden = !controller.local_is_active() # Allows DM to spawn tokens in non-active scene
	
	## Replicate the token and prepare clone function
	get_node(spawn_path).call_deferred("add_child", auto_token, true)
	if controller: controller.add_token(auto_token) # Assigns this token to the currently loaded scene
	auto_token.connect("clone", clone_token)


## For easier replication of any type of token. Takes in the original to be cloned
func clone_token(token: Token2D):
	## Create token
	var auto_token: Node = token_2d.instantiate()
	auto_token.player_owner = 1
	
	## Fill information from original token
	auto_token.is_player = token.is_player
	auto_token.marker = token.marker
	auto_token.position = Vector3(randf_range(-5,5), 0.6, randf_range(-5,5))
	auto_token.name = str(token.name, " clone") # Appends "_clone" to original name
	auto_token.hidden = token.hidden
	auto_token.light = token.light
	auto_token.locked = token.locked
	auto_token.token_index = token.token_index
	auto_token.show_all = token.show_all
	
	## Replicate the token and prepare clone function
	get_node(spawn_path).call_deferred("add_child", auto_token, true)
	if controller: controller.add_token(auto_token) # Assigns this token to the currently loaded scene
	auto_token.connect("clone", clone_token)
	
