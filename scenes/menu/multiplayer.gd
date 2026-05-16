# Authored by Dawn2Dusk
extends Node

@export var game_scene: String = "res://scenes/worlds/game.tscn"

@onready var ip: LineEdit = $CanvasLayer/Connection/IP/Info/LineEdit
@onready var port: LineEdit = $CanvasLayer/Connection/Port/Info/LineEdit
@onready var output_log: RichTextLabel = $CanvasLayer/Connection/DebugOutput/RichTextLabel

func _ready() -> void:
	Lobby.connect("player_connected", joined)
	Lobby.connect("player_disconnected", leave)
	Lobby.connect("server_disconnected", server_ended)
	Lobby.connect("upnp_completed", port_foward)
	$CanvasLayer/Connection/PlayerName/Info/LineEdit.text = Lobby.player_info.name

func _on_line_edit_text_changed(new_text: String) -> void:
	Lobby.player_info.name = new_text


func _on_host_button_pressed() -> void:
	Lobby.create_game(int(port.text))
	output_log.text = str("Creating server at ", ip.text, " with port ", port.text)
	print("Creating server at ", ip.text, " with port ", port.text)


func _on_join_button_pressed() -> void:
	Lobby.join_game(ip.text, int(port.text))
	output_log.text = str("Joining server at ", ip.text, " with port ", port.text)
	print("Joining server at ", ip.text, " with port ", port.text)


func _on_leave_button_pressed() -> void:
	Lobby.remove_multiplayer_peer(int(port.text))
	output_log.text = str("Disconnected from server.")
	print("Disconnected from server.")


@rpc("call_local", "reliable")
func joined(peer_id, player_info):
	output_log.text = str(player_info.name, " joined the server with id ", peer_id)
	print(player_info.name, " joined the server with id ", peer_id)


@rpc("call_local", "reliable")
func leave(peer_id):
	output_log.text = str(peer_id, " left the server.")
	print(peer_id, " left the server.")


@rpc("call_local", "reliable")
func server_ended():
	output_log.text = str("Server Disconnected")
	print("Server Disconnected")


func port_foward(error):
	output_log.text = str(error)
	print("Forwarding Port")


func _on_forward_button_pressed() -> void:
	Lobby.forward_port(int(port.text))
	print("Forwarding port")


func _on_start_game_button_pressed() -> void:
	print(multiplayer.get_peers())
	Lobby.load_game.rpc(game_scene)
