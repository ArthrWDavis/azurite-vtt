# Notes for the future: making this entire import process more memory efficient would be preferred-
# performance could be slower that way, but not to a degree that matters I believe
# Idea: Save all imports as paths, and only have them loaded into memory when called
# Map Integration: SceneResource has map_scale and map_file. When switching to the scene, Image.load_from_file(map_file)
# Token Integration: token_bank is PackedStringArray. When switching do Image.load_from_file(token_bank[token_index])
# Handout Integration: Handout has title and image_file. When switching do Image.load_from_file(handouts[index].image_file)
# Audio Integration: Reference the method for import used by Eclipse Mixer
# Question? Would there need to be a dedicated time to do a memory flush for the unused loaded files?
# Or are they freed automatically when unused?
extends Node

signal assets_reset()
signal assets_imported()

## Manifests
var asset_manifest: Dictionary[String, bool] = {}
var default_manifest: Dictionary[String, bool] = {
	"maps": false,
	"tokens": false,
	"audio": false,
	"handouts": false
}

## Importing Utils
var local_path: String
var alt_path := "E:/Testing"

## Imported Assets
var active_maps: Array[SceneResource]
var active_audio: Array[AudioStreamMP3]
var active_player_tokens: Array[ImageTexture]
var active_npc_tokens: Array[ImageTexture]
var active_handouts: Array[Handout]


func _ready() -> void:
	#local_path = OS.get_executable_path().get_base_dir()
	local_path = alt_path

## Routing function to import all required assets
func import_assets():
	# reset active values
	active_maps.clear()
	active_audio.clear()
	active_player_tokens.clear()
	active_npc_tokens.clear()
	active_handouts.clear()
	
	# read manifest values
	access_manifest()
	
	# import each asset type based on the manifest
	for key in asset_manifest.keys():
		if !asset_manifest.get(key): continue # asset type not present
		match key:
			"maps":
				if import_maps(): print("Maps successfully imported!")
				else: push_error("Maps failed to import!")
			"tokens":
				if import_tokens(): print("Tokens successfully imported!")
				else: push_error("Tokens failed to import!")
			"audio":
				if import_audio(): print("Audio successfully imported!")
				else: push_error("Audio failed to import!")
			"handouts":
				if import_handouts(): print("Handouts successfully imported!")
				else: push_error("Handouts failed to import!")
	
	print("Import finished!")
	assets_imported.emit()


## Opens manifest.json to determine what types of assets need to be imported
func access_manifest():
	## access local path
	var manifest_path := local_path.path_join("manifest.json")
	print(manifest_path)
	
	## create directory access
	if FileAccess.file_exists(manifest_path):
		## open manifest.json
		var file := FileAccess.open(manifest_path, FileAccess.READ)
		var result: Error = FileAccess.get_open_error()
		if result != OK:
			push_error("Failed to access manifest.json")
			return
		
		## parse manifest.json
		var json := JSON.new()
		var error := json.parse(file.get_as_text())
		if error != OK:
			push_error("Failed to parse manifest.json")
			return
		
		## save json data into the local manifest
		var manifest_data = json.data
		asset_manifest = default_manifest.duplicate()
		for key in manifest_data.keys():
			if asset_manifest.has(key):
				asset_manifest.set(key, manifest_data.get(key))
		
		file.close()
		
	else:
		push_error("No manifest exists, cannot continue with import")


func import_maps() -> bool:
	# check that directory exists
	if !DirAccess.dir_exists_absolute(local_path.path_join("assets/maps")): 
		push_error("Map directory does not exist.")
		return false
	
	# open maps.json
	var map_path := local_path.path_join("assets/maps")
	if FileAccess.file_exists(map_path.path_join("maps.json")):
		# open maps.json
		var file := FileAccess.open(map_path.path_join("maps.json"), FileAccess.READ)
		var result: Error = FileAccess.get_open_error()
		if result != OK:
			push_error("Failed to access maps.json")
			return false
		
		# parse maps.json
		var json := JSON.new()
		var error := json.parse(file.get_as_text())
		if error != OK:
			push_error("Failed to parse maps.json")
			return false
		
		# read the maps saved in maps.json
		var map_data = json.data
		if typeof(map_data) == TYPE_ARRAY:
			for map in map_data:
				if typeof(map) == TYPE_DICTIONARY:
					# create new SceneResource
					# import map image
					var image := Image.load_from_file(map_path.path_join(map.get("image")))
					var tex := ImageTexture.create_from_image(image)
					# import map scale
					var map_scale := Vector2(map.get("size_x"), map.get("size_y"))
					# create resource
					var new_map := SceneResource.new(tex, map_scale)
					active_maps.append(new_map)
				else:
					push_warning("List element of maps.json is the wrong type.")
					continue
		else:
			push_warning("maps.json is not a list")
	
	print(active_maps)
	return active_maps.size() > 0


func import_tokens() -> bool:
	# check that directory exists
	if !DirAccess.dir_exists_absolute(local_path.path_join("assets/tokens")): 
		push_error("Token directory does not exist.")
		return false
	
	# import tokens
	if DirAccess.dir_exists_absolute(local_path.path_join("assets/tokens/players")): active_player_tokens = load_images("assets/tokens/players")
	if DirAccess.dir_exists_absolute(local_path.path_join("assets/tokens/npcs")): active_npc_tokens = load_images("assets/tokens/npcs")
	return active_player_tokens.size() > 0 or active_npc_tokens.size() > 0


func import_handouts() -> bool:
	# check that directory exists
	if !DirAccess.dir_exists_absolute(local_path.path_join("assets/handouts")): 
		push_error("Handout directory does not exist.")
		return false
	
	# access the handouts folder
	var new_path := local_path.path_join("assets/handouts")
	var dir := open_directory(new_path)
	if dir == null: return false
	
	# get handout files
	var files := dir.get_files()
	for file in files:
		# for each file, access the image and name and create new handout for it
		if !["png", "jpg"].has(file.get_extension()): continue
		var image := Image.load_from_file(new_path.path_join(file))
		if image == null: continue
		var tex := ImageTexture.create_from_image(image)
		var title := file.get_basename()
		active_handouts.append(Handout.new(tex, title))
	
	# end the import
	return active_handouts.size() > 0


func import_audio() -> bool:
	# check that directory exists
	if !DirAccess.dir_exists_absolute(local_path.path_join("assets/audio")): 
		push_error("Audio directory does not exist.")
		return false
	
	# access the audio folder
	var new_path := local_path.path_join("assets/audio")
	var dir := open_directory(new_path)
	if dir == null: return false
	
	# retrieve audio files
	var files := dir.get_files()
	var fa: FileAccess
	for file in files:
		# access the audio file and save it
		if file.get_extension() != "mp3": continue # skip if not valid file type
		fa = FileAccess.open(new_path.path_join(file), FileAccess.READ)
		var new_audio := AudioStreamMP3.new()
		new_audio.data = fa.get_buffer(fa.get_length())
		active_audio.append(new_audio)
	
	# end the import
	return active_audio.size() > 0


func load_images(dir_target: String) -> Array[ImageTexture]:
	# open new DirAccess at the local path
	var new_path := local_path.path_join(dir_target)
	var dir = open_directory(new_path)
	if dir == null: 
		print("Directory is null")
		return []
	
	# load all images found in that directory
	var temp: Array[ImageTexture]
	var files := dir.get_files()
	for file in files:
		print("Attempting to load file: ", file, " from path ", new_path.path_join(file))
		if !["png", "jpg"].has(file.get_extension()): continue
		var image := Image.load_from_file(new_path.path_join(file))
		if image == null: continue
		temp.append(ImageTexture.create_from_image(image))
	
	# return all loaded images as textures
	print("Load Images: ", temp)
	return temp


func open_directory(dir_target: String) -> DirAccess:
	var dir = DirAccess.open(dir_target)
	var result := DirAccess.get_open_error()
	if result != OK:
		push_warning("Failed to open DirAccess at the local path. Result = ", result)
		return null
	else:
		return dir
