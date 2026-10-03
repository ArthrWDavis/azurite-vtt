### Original Script referenced from docs.godotengine.org
### Edits by Dawn2Dusk
extends Node

## Saved data for this player
var player_data: Dictionary = {
	"username": "default",
	"color": Vector3i(255, 255, 255)
}
var save_loaded: bool = false

func _ready():
	load_game()

## Gets this player's username
func get_username() -> String:
	return player_data.username

## Sets this player's username
func set_username(new_name: String):
	player_data.set("username", new_name)

## Write player data to a save file
func save_game():
	var save_file: FileAccess = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	var json_string: String = JSON.stringify(player_data)
	
	save_file.store_line(json_string)

## Load from the save file into player data
func load_game():
	## Check if file exists
	if !FileAccess.file_exists("user://savegame.save"): 
		## It does not, do not attempt to load
		save_loaded = true
		return
	
	var save_file: FileAccess = FileAccess.open("user://savegame.save", FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		## Create helpers
		var json_string: String = save_file.get_line()
		var json: JSON = JSON.new()
		
		## Parse the save file
		var parse_result: Error = json.parse(json_string)
		if !parse_result == OK:
			## There was an error, do not load
			print("JSON Parse Error:", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
			continue
		
		## Copy loaded data to player data
		var data: Variant = json.data
		player_data.set("username", data["username"])
		player_data.set("color", data["color"])
	
	## Finish loading
	save_loaded = true
	return
