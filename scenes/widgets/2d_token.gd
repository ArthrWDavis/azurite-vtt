# Authored by Dawn2Dusk
class_name Token2D extends Token

@export var texture: Texture
@export var sprite: MeshInstance3D
@export var trackpad: Trackpad

var initialized: bool = false

#func _enter_tree() -> void:
	#set_multiplayer_authority(player_owner)


func _init() -> void:
	if texture and sprite:
		sprite.material_override.set_shader_parameter("sprite", texture)


func _ready() -> void:
	print(player_owner)
	trackpad = get_tree().get_first_node_in_group("Trackpad")
	position.y = 0.6
	setup_token()


func setup_token():
	set_multiplayer_authority(player_owner)
	print("Ready Multiplayer authority: ", get_multiplayer_authority(), " (", multiplayer.get_unique_id(), ")")
	print("Ready Player owner: ", player_owner, " (", multiplayer.get_unique_id(), ")")


@warning_ignore("unused_parameter")
func _on_selection_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	# Determine which mouse button was clicked.
	if Input.is_action_just_pressed("left_click"):
		print("Token Left Clicked (", multiplayer.get_unique_id(), ")")
		if !is_multiplayer_authority(): 
			print("Is not the owner")
			return
		# Toggle whether the token is moving
		if moving:
			# Disables movement, and removes from trackpad listener list
			print("Ending Movement")
			trackpad.remove_listener()
			trackpad.disconnect("mouse", relocate)
			trackpad.disconnect("clicked", end_movement)
			moving = false
		else: 
			# Enables movement, and takes priority in the trackpad as a listener
			print("Ready to move")
			trackpad.add_listener()
			trackpad.connect("mouse", relocate)
			trackpad.connect("clicked", end_movement)
			moving = true
	elif Input.is_action_just_pressed("right_click"):
		print("Token Right Clicked (", multiplayer.get_unique_id(), ")")
		

@rpc("any_peer","call_remote","unreliable")
func relocate(new_loc: Vector3):
	# Set token to new location passed by trackpad
	if moving and is_multiplayer_authority():
		position = Vector3(new_loc.x, position.y, new_loc.z)
		relocate.rpc(new_loc)


func end_movement():
	print("Ending Movement")
	trackpad.remove_listener()
	trackpad.disconnect("mouse", relocate)
	trackpad.disconnect("clicked", end_movement)
	moving = false


func _on_multiplayer_synchronizer_tree_entered() -> void:
	if initialized: return
	print("Setting authority to ", player_owner)
	await get_tree().create_timer(0.1).timeout
	set_multiplayer_authority(player_owner)
	initialized = true
	print("Synched Multiplayer authority: ", get_multiplayer_authority(), " (", multiplayer.get_unique_id(), ")")
	print("Synched Player owner: ", player_owner, " (", multiplayer.get_unique_id(), ")")
