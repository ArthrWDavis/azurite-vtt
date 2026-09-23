### Authored by Dawn2Dusk
@abstract class_name Token extends Node3D

## S = Synchronised

## Token Facts
@export var player_owner: int = -1 #S
var moving: bool = false
var set_up: bool = false

func _ready() -> void:
	pass

## Deprecated, but probably shouldn't be
#@rpc("authority","call_local","reliable")
#func set_authority(id: int):
	#player_owner = id
	#set_multiplayer_authority(player_owner)
