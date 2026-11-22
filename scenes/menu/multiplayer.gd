### Authored by Dawn2Dusk
extends Node

## Scene Nodes
@onready var server_ip: LineEdit = $CanvasLayer/Connection/Middle/VBox/TabContainer/HostButtons/IP/LineEdit
@onready var host_password: LineEdit = $CanvasLayer/Connection/Middle/VBox/TabContainer/HostButtons/Password/LineEdit
@onready var join_code: LineEdit = $CanvasLayer/Connection/Middle/VBox/TabContainer/IP/JoinCode/LineEdit
@onready var guest_password: LineEdit = $CanvasLayer/Connection/Middle/VBox/TabContainer/IP/Password/LineEdit
@onready var port: LineEdit = $CanvasLayer/Connection/Middle/VBox/Port/Info/LineEdit
@onready var output_log: RichTextLabel = $CanvasLayer/Connection/DebugOutput/RichTextLabel
@onready var player_list: MenuButton = $CanvasLayer/Connection/Middle/VBox/PlayerList/PlayerList
@onready var new_code: RichTextLabel = $CanvasLayer/Connection/Middle/VBox/TabContainer/HostButtons/GeneratedCode/NewCode

@export var toggled_buttons: Array[Button]

var menu_toggled: bool = true # If the menu is displayed

## Connect signals for server
func _ready() -> void:
	Globals.in_menu = menu_toggled
	Lobby.connect("player_connected", joined)
	Lobby.connect("player_disconnected", leave)
	Lobby.connect("server_disconnected", server_ended)
	Lobby.connect("upnp_completed", port_foward)
	$CanvasLayer/Connection/Middle/VBox/PlayerName/Info/LineEdit.text = SaveSystem.get_username() if SaveSystem.get_username() else ""
	player_list.get_popup().set_item_text(0, Lobby.player_info.name)

## Line edit to set player's name in 'player_info'
func _on_line_edit_text_changed(new_text: String) -> void:
	Lobby.player_info.name = new_text
	Lobby.player_info.color = Vector3(randi() % 256, randi() % 256, randi() % 256)
	SaveSystem.set_username(new_text)
	player_list.get_popup().set_item_text(0, Lobby.player_info.name)

## Creates a server and sets this player as the Host
func _on_host_button_pressed() -> void:
	#new_code.text = NetworkCodec.encode(server_ip.text, host_password.text)
	#if server_ip.text.is_empty():
		#return
	Lobby.create_game(int(port.text))
	Globals.is_dm = true
	output_log.text = str("Creating server at ", server_ip.text, " with port ", port.text)
	print("Creating server at ", server_ip.text, " with port ", port.text)

## Joins a server on the given IP/Port as a player/guest
func _on_join_button_pressed() -> void:
	#var ip: String = NetworkCodec.decode(join_code.text, guest_password.text)
	#print(ip)
	#if !ip.is_valid_ip_address(): return
	Lobby.join_game(join_code.text, int(port.text))
	output_log.text = str("Joining server at ", join_code.text, " with port ", port.text)
	print("Joining server at ", join_code.text, " with port ", port.text)

## Exits the server if a Player, closes the server if Host
func _on_leave_button_pressed() -> void:
	Lobby.remove_multiplayer_peer(int(port.text))
	Globals.is_dm = false
	output_log.text = str("Disconnected from server.")
	print("Disconnected from server.")

## Debug display
@rpc("call_local", "reliable")
func joined(peer_id, player_info):
	output_log.text = str(player_info.name, " joined the server with id ", peer_id)
	print(player_info.name, " joined the server with id ", peer_id)
	if peer_id == multiplayer.get_unique_id():
		player_list.get_popup().set_item_text(0, player_info.name)
	else:
		player_list.get_popup().add_item(player_info.name, peer_id)

## Debug display
@rpc("call_local", "reliable")
func leave(peer_id):
	output_log.text = str(peer_id, " left the server.")
	print(peer_id, " left the server.")
	if peer_id != multiplayer.get_unique_id():
		player_list.get_popup().remove_item(player_list.get_popup().get_item_index(peer_id))

## Debug display
@rpc("call_local", "reliable")
func server_ended():
	output_log.text = str("Server Disconnected")
	print("Server Disconnected")
	player_list.get_popup().clear(true)
	player_list.get_popup().add_item(Lobby.player_info.get("name"))

## Debug display
func port_foward(error):
	output_log.text = str(error)
	print("Forwarding Port")

## Uses UPNP to open the server to the internet
func _on_forward_button_pressed() -> void:
	Lobby.forward_port(int(port.text))
	print("Forwarding port")

## Deprecated - sends players to a different scene
#func _on_start_game_button_pressed() -> void:
	#print(multiplayer.get_peers())
	#Lobby.load_game.rpc(game_scene)

## Toggles the activation of the menu
func toggle_menu(toggle: bool):
	Globals.in_menu = toggle
	$CanvasLayer/Connection.visible = toggle
	menu_toggled = toggle
	for button: Button in toggled_buttons:
		button.disabled = !toggle
	$CanvasLayer/MenuToggle/Menu_Icon.visible = !toggle
	$CanvasLayer/MenuToggle/Close_Icon.visible = toggle

## Input: Filters by the menu toggle (TODO: Turn off other inputs when the menu is open)
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("menu") and !$CanvasLayer/Connection/Middle/VBox/PlayerName/Info/LineEdit.is_editing():
		toggle_menu(!menu_toggled)

## Connected to the toggle button, toggles the menu
func _menu_toggle() -> void:
	toggle_menu(!menu_toggled)

## Copy the server code to clipboard
func _on_clipboard_pressed() -> void:
	DisplayServer.clipboard_set(new_code.text)

## Runs the import functions
func _on_import_button_pressed() -> void:
	AssetLoader.import_assets()
