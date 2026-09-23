### Authored by Dawn2Dusk
extends Node

## Saved data for this player
var player_data: Dictionary = {
	"username": "default"
}

## Gets this player's username
func get_username() -> String:
	return player_data.username

## Sets this player's username
func set_username(new_name: String):
	player_data.set("username", new_name)
