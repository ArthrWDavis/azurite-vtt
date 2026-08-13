## Handles facet loading.
extends Node


## The facets dictionary.
var facets: Dictionary = {}

## The mapping of facet directories to their types.
var TYPE_DIR_MAP: Dictionary = {
    "abilities": "ability",
    "backgrounds": "background",
    "classes": "class",
    "conditions": "condition",
    "equipment/armor": "armor",
    "equipment/coins": "coin",
    "equipment/tools": "tool",
    "equipment/weapons": "weapon",
    "feats": "feat",
    "monsters": "monster",
    "skills": "skill",
    "species": "species",
    "spells": "spell",
    "subclasses": "subclass"
}


## Initialises this class.
func _init() -> void:
    print("FacetLoader initialised!")

## Loads the facets to the [member FacetLoader.facets] dictionary.
## [br]
## [br]
## [param base_path]: The base path to the facets directory.
func load_facets(base_path: String = "res://globals/resources/facets/") -> void:
    facets.clear()

    for dir_path in TYPE_DIR_MAP:
        _load_facets_from_dir(base_path.path_join(dir_path), TYPE_DIR_MAP[dir_path])

    print("Loaded %d facet types." % facets.size())
    for type_name in facets:
        print("  %s: %d facets" % [type_name, facets[type_name].size()])

## Gets a facet from the [member FacetLoader.facets] dictionary.
func get_facet(type: String, id: String) -> FacetResource:
    # If the type or ID is empty, inform and return empty Facet
    if type.is_empty() or id.is_empty():
        print("type or id is empty")

    # Return facet
    if facets.has(type) and facets[type].has(id):
        return facets[type][id]

    push_error("Failed to find facet of type %s with id %s" % [type, id])
    return FacetResource.new()

## Gets all facets of a type from the [member FacetLoader.facets] dictionary.
## [br]
## [br]
## [param type]: The type of the facets. Defaults to an empty string, which returns all facets.
func get_facets(type: String = "") -> Array[FacetResource]:
    var arr: Array[FacetResource] = []

    # If only type is specified, return all facets of the type
    if not type.is_empty():
        print("Fetching facets of type: %s" % type)
        if facets.has(type):
            for f in facets[type].values(): arr.append(f)
        else:
            print("Failed to find facets of type %s" % type)

    # Otherwise, return all facets
    else:
        print("Returning all facets")
        for t in facets:
            for f in facets[t].values(): arr.append(f)

    return arr

## Saves a facet to a file.
## [br]
## [br]
## [param facet]: The facet to save.
func save_facet(facet: FacetResource) -> bool:
    # If the facet doesn't have an id or type...
    if facet.id.is_empty() or facet.type.is_empty():
        # ...push an error...
        push_error("Facet must have an id and type")
        # ...and return false
        return false

    # Get the facet's path
    # TODO: Replace this with better logic later perhaps
    var facet_path = "res://globals/resources/facets/" + TYPE_DIR_MAP[facet.type] + "/" + facet.id + ".json"

    var text = JSON.stringify(facet.to_dict(), "    ")

    var file = FileAccess.open(facet_path, FileAccess.WRITE)
    if not file:
        push_error("Failed to write to facet file: %s" % facet_path)
        return false

    # Write the facet to the file and close
    file.store_string(text)
    file.close()

    print("Saved facet %s to %s" % [facet.id, facet_path])
    return true

""" —————————————————————————————————————————————
                    INTERNALS
————————————————————————————————————————————— """

## Loads facets from a directory.
## [br]
## [br]
## [param dir_path]: The path to the directory.
## [br]
## [param type_name]: The name of the facet type.
func _load_facets_from_dir(dir_path: String, type_name: String) -> void:
    # If the path doesn't exist, return
    if not DirAccess.dir_exists_absolute(dir_path): return

    # Open the directory
    var dir = DirAccess.open(dir_path)

    # If the directory couldn't be opened, return
    if not dir:
        push_error("Failed to open facet directory: %s" % dir_path)
        return

    # List the directory
    dir.list_dir_begin()
    var file_name = dir.get_next()

    # While there are more files...
    while file_name != "":
        # Get the full path
        var full_path = dir_path.path_join(file_name)

        # If the file is a directory, recurse
        if dir.current_is_dir(): _load_facets_from_dir(full_path, type_name)
        # Or, if it's a JSON file, load it
        elif file_name.ends_with(".json"): _load_facet_file(full_path, type_name)

        # Get the next file
        file_name = dir.get_next()

    # Close the directory
    dir.list_dir_end()

## Loads a facet file.
## [br]
## [br]
## [param full_path]: The full path to the file.
## [br]
## [param type_name]: The name of the facet type.
func _load_facet_file(file_path: String, facet_type: String) -> void:
    # Open the file with read access
    var file = FileAccess.open(file_path, FileAccess.READ)

    # If the file couldn't be opened...
    if not file:
        # ...push an error...
        push_error("Failed to open facet file: %s" % file_path)
        # ...and return
        return

    # Get the file's contents and close the file
    var text = file.get_as_text()
    file.close()

    # Parse the JSON
    var json = JSON.new()
    var error = json.parse(text)

    # If the JSON couldn't be parsed...
    if error != OK:
        # ...push an error...
        push_error("JSON parse error in %s: %s (line %d)" % [
            file_path, json.get_error_message(), json.get_error_line()
        ])
        # ...and return
        return

    # Get the JSON data
    var data = json.get_data()

    # If the data isn't a dictionary, return
    if not data is Dictionary:
        push_error("JSON in %s is not a dictionary" % file_path)
        return

    # Get the facet ID
    var facet_id = data.get("id", "")
    # If the facet ID is empty, use the file name sans the extension
    if facet_id.is_empty():
        data["id"] = file_path.get_file().get_basename()

    # Create the FacetResource
    var facet = FacetResource.from_dict(facet_type, facet_id, data)
    facet.resource_path = file_path

    # Store in the registry if it isn't already there
    if not facets.has(facet_type): facets[facet_type] = {}

    facets[facet_type][facet_id] = facet
    print("Loaded %s facet: %s" % [facet_type, facet_id])
