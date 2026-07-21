# Authored by Dawn2Dusk
class_name Token extends Node3D

@export var player_owner: int = 1
var moving: bool = false

func _ready() -> void:
	pass

#@rpc("authority","call_local","reliable")
#func set_authority(id: int):
	#player_owner = id
	#set_multiplayer_authority(player_owner)
