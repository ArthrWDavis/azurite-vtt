extends Node

## Manifests
var asset_manifest: Dictionary[String, bool] = {}
var default_manifest: Dictionary[String, bool] = {
	"maps": false,
	"tokens": false,
	"audio": false,
	"handouts": false
}

## Importing Utils
var dir: DirAccess

## Imported Assets
var active_maps: Array[Scene]
var active_audio: Array[AudioStreamMP3]
var active_tokens: Array[ImageTexture]
var active_handouts: Array[Handout]

# Find manifest.json
# create new active_manifest based on stored values
# for each active manifest value, run the appropriate intake function
# indicate success or failure of process

# Debug - remove on completion
func _ready() -> void:
	import_assets()


func import_assets():
	access_manifest()
	return
	

func access_manifest():
	## access local path
	var manifest_path := OS.get_executable_path().get_base_dir() + "\\manifest.json"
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
		
		## save the json into the local manifest
		var manifest_data = json.data
		asset_manifest = default_manifest.duplicate()
		for key in manifest_data.keys():
			if key == "$schema": continue
			elif asset_manifest.has(key):
				asset_manifest.key = manifest_data.key
		
	else:
		push_error("No manifest exists, can not continue with import")
