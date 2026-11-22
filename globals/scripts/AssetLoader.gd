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

## Imported Assets
var active_maps: Array[ImageTexture]
var active_audio: Array[AudioStreamMP3]
var active_tokens: Array[ImageTexture]
var active_handouts: Array[Handout]

# Find manifest.json
# create new active_manifest based on stored values
# for each active manifest value, run the appropriate intake function
# indicate success or failure of process


func _ready() -> void:
	local_path = OS.get_executable_path().get_base_dir()

## Routing function to import all required assets
func import_assets():
	# reset active values
	active_maps.clear()
	active_audio.clear()
	active_tokens.clear()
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
	active_maps = load_images("maps")
	print(active_maps)
	return active_maps.size() > 0


func import_tokens() -> bool:
	active_tokens = load_images("tokens")
	return active_tokens.size() > 0


func import_handouts() -> bool:
	# access the handouts folder
	var new_path := local_path.path_join("handouts")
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
	# access the audio folder
	var new_path := local_path.path_join("audio")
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
