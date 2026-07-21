# Authored by Dawn2Dusk
extends MultiplayerSpawner

@export var token_2d: PackedScene


func _ready() -> void:
	if !multiplayer.is_server(): return
	spawn_player(1)
	
	print("My id is ", multiplayer.get_unique_id())
	print("Connected peers: ", multiplayer.get_peers())
	
	#await get_tree().create_timer(0.1).timeout
	for id in multiplayer.get_peers():
		print("Replicated Player ID: ", id)
		spawn_player(id)


func spawn_player(id: int) -> void:
	print("Spawning player for id ", id)
	
	var auto_token: Node = token_2d.instantiate()
	auto_token.player_owner = id
	auto_token.position = Vector3(randf_range(-5,5), 0.6, randf_range(-5,5))
	auto_token.name = str(id)
	#auto_token.set_multiplayer_authority(id)
	get_node(spawn_path).call_deferred("add_child", auto_token, true)
