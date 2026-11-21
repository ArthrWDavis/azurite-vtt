### Original Script pulled from docs.godotengine.org
### Edits by Dawn2Dusk
extends Node

# Autoload named Lobby

## These signals can be connected to by a UI lobby scene or the game scene.
signal player_connected(peer_id, player_info)
signal player_disconnected(peer_id)
signal player_spawned(peer_id)
signal server_disconnected
signal upnp_completed(error)

const PORT = 7000
const DEFAULT_SERVER_IP = "127.0.0.1" # IPv4 localhost
const MAX_CONNECTIONS = 20

## This will contain player info for every player,
## with the keys being each player's unique IDs.
var players = {}

## This is the local player info. This should be modified locally
## before the connection is made. It will be passed to every other peer.
## For example, the value of "name" can be set to something the player
## entered in a UI scene.
var player_info = {
	"name": "Name",
	"color": Vector3(0,0,0)
	}

var players_loaded = 0

var thread: Thread = null
var upnp: UPNP

func _ready():
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	#player_info.name = SaveSystem.player_data.get("username")


func forward_port(port = PORT):
	if !upnp:
		thread = Thread.new()
		thread.start(_upnp_setup.bind(port))


func _upnp_setup(server_port):
	upnp = UPNP.new()
	var err = upnp.discover()
	
	if err != OK:
		push_error(str(err))
		upnp_completed.emit(err)
	
	if upnp.get_gateway() and upnp.get_gateway().is_valid_gateway():
		upnp.add_port_mapping(server_port, server_port, ProjectSettings.get_setting("application/config/name"), "UDP")
		upnp.add_port_mapping(server_port, server_port, ProjectSettings.get_setting("application/config/name"), "TCP")
		upnp_completed.emit.call_deferred(OK)
		return


func _exit_tree() -> void:
	if thread:
		thread.wait_to_finish()


func join_game(address = "", port: int = PORT):
	print("In Join Game: ", address, ", ", port)
	if address.is_empty():
		address = DEFAULT_SERVER_IP
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(address, port)
	print("Creating client: ", error)
	if error:
		print("Failed to join server: ", error)
		return error
	multiplayer.multiplayer_peer = peer


func create_game(port: int = PORT):
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(port, MAX_CONNECTIONS)
	print("Created peer: ", peer, " | Success: ", error)
	if error:
		print("Failed to create server: ", error)
		return error
	multiplayer.multiplayer_peer = peer

	players[1] = player_info
	player_connected.emit(1, player_info)


func remove_multiplayer_peer(port: int = PORT):
	print("Removing peer.")
	if !multiplayer: return
	if multiplayer.is_server() and upnp != null:
		for peer: int in multiplayer.get_peers():
			multiplayer.multiplayer_peer.disconnect_peer(peer)
		upnp.delete_port_mapping(port)
	
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players.clear()


## When the server decides to start the game from a UI scene,
## do Lobby.load_game.rpc(filepath)
@rpc("call_local", "reliable")
func load_game(game_scene_path):
	get_tree().change_scene_to_file(game_scene_path)


## Every peer will call this when they have loaded the game scene.
@rpc("any_peer", "call_local", "reliable")
func player_loaded():
	if multiplayer.is_server():
		players_loaded += 1
		if players_loaded == players.size():
			$/root/Game.start_game()
			players_loaded = 0


## When a peer connects, send them my player info.
## This allows transfer of all desired data for each player, not only the unique ID.
func _on_player_connected(id):
	_register_player.rpc_id(id, player_info)


@rpc("any_peer", "reliable")
func _register_player(new_player_info):
	var new_player_id = multiplayer.get_remote_sender_id()
	players[new_player_id] = new_player_info
	player_connected.emit(new_player_id, new_player_info)


func _on_player_disconnected(id):
	players.erase(id)
	player_disconnected.emit(id)


func _on_connected_ok():
	var peer_id = multiplayer.get_unique_id()
	players[peer_id] = player_info
	player_connected.emit(peer_id, player_info)


func _on_connected_fail():
	remove_multiplayer_peer()


func _on_server_disconnected():
	remove_multiplayer_peer()
	players.clear()
	server_disconnected.emit()


func _enter_tree() -> void:
	print("Player entered tree")
	player_spawned.emit(multiplayer.get_unique_id())
