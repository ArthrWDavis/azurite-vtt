# Authored by Dawn2Dusk

extends Node3D
class_name Trackpad

signal mouse(position: Vector3)
signal clicked

var sharing: bool = false
var listener_count: int = 0

var target_token: Node3D
var screen_size: Vector2i
var screen_origin: Vector2
var mouse_loc: Vector2
var offset: Vector2
var new_loc: Vector3


func add_listener():
	listener_count += 1
	if listener_count >= 1:
		# Tell trackpad to send location to listeners and move it above the rest of the scene
		sharing = true
		position.y = 0.7


func remove_listener():
	listener_count -= 1
	if listener_count <= 0:
		# Tell trackpad to stop calculating positions and move it below the rest of the scene
		sharing = false
		position.y = 0.5


func _on_input_event(_camera: Node, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if !sharing: return
	
	if event is InputEventMouseMotion:
		# Broadcast Mouse Motion
		print("Mouse is at: ", event_position)
		mouse.emit(event_position)
	elif event.is_action_pressed("left_click"):
		# Broadcast Left Click
		print("Clicked Trackpad")
		clicked.emit()
