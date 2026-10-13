### Authored by Dawn2Dusk
class_name Trackpad extends Node3D

## Signals for input links
signal mouse(position: Vector3)
signal clicked

## Sharing info
var sharing: bool = false
var listener_count: int = 0

## Trackers for math (I don't think that math is here anymore)
var target_token: Node3D
var screen_size: Vector2i
var screen_origin: Vector2
var mouse_loc: Vector2
var offset: Vector2
var new_loc: Vector3


func _ready() -> void:
	Lobby.connect("player_disconnected", on_disconnect)

## Link new node
func add_listener():
	listener_count += 1
	if listener_count >= 1:
		## Tell trackpad to send location to listeners and move it above the rest of the scene
		sharing = true
		position.y = 0.7

## Remove node
func remove_listener():
	listener_count -= 1
	if listener_count <= 0:
		## Tell trackpad to stop calculating positions and move it below the rest of the scene
		sharing = false
		position.y = 0.5

## Detects inputs: filters by hotkeys (set in Project/Project Settings/Input Map)
## Emits "clicked" on left click released
func _on_input_event(_camera: Node, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if !sharing or Globals.in_menu: return # Isn't broadcasting, exit
	
	if event is InputEventMouseMotion:
		## Broadcast Mouse Motion
		mouse.emit(event_position)
	elif event.is_action_released("left_click"):
		## Broadcast Left Click Released
		clicked.emit()

## Reset this node if the player disconnects from the server
func on_disconnect(_peer_id):
	if listener_count > 0:
		remove_listener()
