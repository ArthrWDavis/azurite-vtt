### Authored by Dawn2Dusk
class_name Token2D extends Token

signal clone(token: Token2D)

## S = Synchronised
## Scene nodes
@onready var sync: MultiplayerSynchronizer = $MultiplayerSynchronizer
@onready var owned: MeshInstance3D = $Owned
@onready var selected: MeshInstance3D = $Selected
@onready var shown: MeshInstance3D = $Shown
@onready var light: OmniLight3D = $OmniLight3D

## Token rendering
@export_category("Rendering")
@export var texture: Texture
@export var sprite_lit: MeshInstance3D
@export var sprite_unlit: MeshInstance3D
var sprite: MeshInstance3D

## Banks
@export_category("Token Banks")
@export var player_bank: String
@export var npc_bank: String

## Visibility and Access
var initialized: bool = false
var show_all: bool = false
@export var hidden: bool = false # S - Utilized for scenes. If true, will not be revealed to players no matter what (the DM has an override)
@export var locked: bool = false # S - Toggles if players can move this token
@export var is_player: bool = true # S - Toggles if players have access to the token

## Local trackers
@export_category("Processing")
@export var trackpad: Trackpad
var token_bank: Array[ImageTexture]
@export var token_index: int = 0 # S
@export var marker: bool = false # S
var token_cooldown: bool = false

func _enter_tree() -> void:
	## Assigns this token's owner based on the name
	set_multiplayer_authority(name_parser())

## Reads the name of the node and returns the owner
func name_parser() -> int:
	return name.get_slice("_", 1).to_int() if name.get_slice("_", 1).to_int() != 0 else 1

@rpc("any_peer", "call_local", "reliable") ## Updates this name with new owner ID
func name_updater(index: int):
	name = str("token_", index, "_", name.get_slice("_", 2))

## Initializes the token renderer
func _init() -> void:
	if texture and sprite_unlit and sprite_lit:
		sprite_lit.material_override.set_shader_parameter("sprite", texture)
		sprite_unlit.material_override.set_shader_parameter("sprite", texture)

## Initial details (processing)
func _ready() -> void:
	print("New token! Owner is ", player_owner, " | Token display is ", token_index)
	trackpad = get_tree().get_first_node_in_group("Trackpad")
	position.y = 0.6
	setup_token()

## Runs every frame
func _process(_delta: float) -> void:
	## Polling to check if this token is ready
	if player_owner > 0 and !set_up:
		setup_token()

## Fill in initial information
func setup_token():
	await get_tree().create_timer(0.1).timeout
	## Set up the displayed sprite
	print("Setup Token! Owner is ", player_owner, " | Token display is ", token_index)
	set_up = true
	
	## Setup token image loading
	token_bank = AssetLoader.active_player_tokens if is_player else AssetLoader.active_npc_tokens
	sprite = sprite_unlit if is_player or marker else sprite_lit
	light.visible = (is_player or marker)
	
	## Hide this token on creation if a marker
	if marker and !multiplayer.is_server():
		sprite.visible = false
		owned.visible = false
		selected.visible = false
	
	## Set initial rendering
	texture = token_bank[token_index]
	sprite.material_override.set_shader_parameter("sprite", texture)
	call_deferred("change_visibility", show_all)
	if multiplayer.is_server(): # Override for DM
		visible = true
		sprite.visible = true
	
	## DEBUG
	print("Ready Multiplayer authority: ", get_multiplayer_authority(), " (", multiplayer.get_unique_id(), ")")
	print("Ready Player owner: ", player_owner, " (", multiplayer.get_unique_id(), ")")

@rpc("any_peer", "call_local", "reliable") ## Takes ownership during runtime
func assume_owner(new_owner: int):
	## Updates owner
	player_owner = new_owner
	set_multiplayer_authority(player_owner)
	
	## Changes for replication support
	name_updater(new_owner)
	if multiplayer.get_unique_id() == new_owner:
		owned.show()
	else:
		owned.hide()

@rpc("any_peer", "call_local", "reliable") ## Sets whether this token is visible for players
func change_visibility(toggle: bool):
	print("Changing visibility of token ", self, " for ", multiplayer.get_unique_id())
	if hidden: return # Exit if this token is forcibly hidden
	if !multiplayer.is_server():
		## Toggle visibility for players
		visible = toggle
		sprite.visible = !marker
	else:
		## Toggle visibility display for DM
		shown.visible = toggle
	
	## Update index
	show_all = toggle

@rpc("any_peer", "call_local", "reliable") ## Activation of token for scene management
func toggle_active(toggle: bool, replicate: bool = true):
	#visible = toggle
	hidden = !toggle
	if multiplayer.is_server():
		## Changes the token's visibility for the DM
		visible = toggle
		print("Changing token to ", toggle, " for host")
		if toggle and replicate:
			## Sets this token's visibility to its appropriate setting
			change_visibility.rpc(show_all)
			
	else:
		if toggle:
			return # This pathway is irrelevant because of the DM's processes
		else:
			## Hides the token
			print("Hiding this token")
			visible = false


@rpc("any_peer","call_local","reliable") ## Turns this token's light on or off
func toggle_light():
	if is_multiplayer_authority():
		light.visible = !light.visible


@rpc("any_peer", "call_local", "reliable") ## Changes what sprite this token displays (pulls from bank)
func update_texture(forward: bool = true):
	if token_bank.size() == 0: return
	
	## Move to another index
	token_index = token_index + 1 if forward else token_index - 1
	if token_index >= token_bank.size():
		token_index = 0 # loop to beginning
	elif token_index < 0:
		token_index = token_bank.size() - 1 # loop to end
	
	## Set new texture
	texture = token_bank[token_index]
	sprite.material_override.set_shader_parameter("sprite", texture)


@warning_ignore("unused_parameter") ## Handles input events: filters by hotkeys (set in Project/Project Settings/Input Map)
func _on_selection_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	## Determine which mouse button was clicked
	if (locked and !Globals.is_dm) or Globals.in_menu: return
	
	## Left: Assume Owner (shift), Clone (ctrl), Move (blank)
	if Input.is_action_just_pressed("left_click"):
		if token_cooldown: return # Do not take action if on cooldown
		if Input.is_action_pressed("shift") and (is_player or multiplayer.is_server()):
			## Attempt to change the owner
			print("Shift left click pressed")
			assume_owner.rpc(multiplayer.get_unique_id())
			return
		
		elif Input.is_action_pressed("control") and multiplayer.is_server():
			## Clone this token
			if token_cooldown: return # Do not take action if on cooldown
			clone.emit(self)
			token_cooldown = true
			await Buffer.wait(.1)
			token_cooldown = false
			return
		
		print("Token Left Clicked (", multiplayer.get_unique_id(), ")")
		if !is_multiplayer_authority() and !multiplayer.is_server(): 
			print("Is not the owner")
			return # Cancel further processes, this isn't the owner/DM
		
		## Move the token
		if moving:
			## Disables movement, and removes from trackpad listener list
			## This section may be redundant lmao
			print("Ending Movement")
			trackpad.remove_listener()
			trackpad.disconnect("mouse", relocate)
			trackpad.disconnect("clicked", end_movement)
			moving = false
		else:
			## Enables movement, and takes priority in the trackpad as a listener
			print("Ready to move")
			selected.show()
			trackpad.add_listener()
			trackpad.connect("mouse", relocate)
			trackpad.connect("clicked", end_movement)
			moving = true
	
	## Right: Next Token (blank), Display (shift), Delete (ctrl), Light (alt)
	elif Input.is_action_just_pressed("right_click"):
		if token_cooldown: return # Do not take action if on cooldown
		if multiplayer.is_server():
			if Input.is_action_pressed("shift"):
				## Toggle visibility
				print("Shift right click pressed")
				change_visibility.rpc(!show_all)
				token_cooldown = true
				await Buffer.wait(.1)
				token_cooldown = false
				return
			elif Input.is_action_pressed("control"):
				## Delete the token
				print("Delete this token")
				destroy.rpc_id(1)
			elif Input.is_action_pressed("alt"):
				## Toggle light visibility
				toggle_light.rpc()
				token_cooldown = true
				await Buffer.wait(.1)
				token_cooldown = false
			else:
				## Cycle to the next token sprite
				print("Token (", self, ") Right Clicked (", multiplayer.get_unique_id(), ")")
				update_texture.rpc()
				token_cooldown = true
				await Buffer.wait(.1)
				token_cooldown = false
				
	## Scroll Up/Down: Easier method to change token sprite
	elif Input.is_action_just_pressed("scroll_up") and multiplayer.is_server():
		## Up = Next
		if token_cooldown: return # Do not take action if on cooldown
		print("Scrolling on token")
		update_texture.rpc()
		token_cooldown = true
		await Buffer.wait(.1)
		token_cooldown = false
	elif Input.is_action_just_pressed("scroll_down") and multiplayer.is_server():
		## Down = Prev
		if token_cooldown: return # Do not take action if on cooldown
		print("Scrolling on token")
		update_texture.rpc(false)
		token_cooldown = true
		await Buffer.wait(.1)
		token_cooldown = false


@rpc("any_peer","call_local","reliable") ## Delete this token
func destroy():
	## Server assumes ownership
	assume_owner.rpc(1)
	sync.public_visibility = false
	if multiplayer.is_server():
		## Actually delete the token
		await get_tree().create_timer(0.1).timeout
		queue_free()


@rpc("any_peer","call_remote","unreliable") ## Move the token (signal by trackpad)
func relocate(new_loc: Vector3, override: bool = false):
	## Set token to new location passed by trackpad
	if (moving or override) and is_multiplayer_authority():
		position = Vector3(new_loc.x, position.y, new_loc.z)
		
	elif multiplayer.is_server():
		## Override movement for the host
		relocate.rpc(new_loc, true)

## Disconnect this token from the trackpad
func end_movement():
	print("Ending Movement")
	trackpad.remove_listener()
	trackpad.disconnect("mouse", relocate)
	trackpad.disconnect("clicked", end_movement)
	moving = false
	selected.hide()

@rpc("any_peer", "call_local", "reliable") ## Disables the ability for players to use this token
func toggle_lock(toggle: bool):
	locked = toggle
	if toggle:
		if moving: end_movement()
		
