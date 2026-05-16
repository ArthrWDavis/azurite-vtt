## A resource representing a facet.
class_name FacetResource
extends Resource

## The ID of this facet.
@export var id: String = ""
## The type of this facet.
@export var type: String = ""
## The data associated with this facet.
@export var data: Dictionary = {}

## Converts a [Dictionary] to a FacetResource.
## [br]
## [br]
## [param facet_type]: The type of the facet.
## [br]
## [param facet_id]: The id of the facet.
## [br]
## [param facet_data]: The facet's data.
## [br]
## [br]
## [b]Returns:[/b] A [FacetResource].
static func from_dict(
    facet_type: String,
    facet_id: String,
    facet_data: Dictionary
) -> FacetResource:
    var facet = FacetResource.new()
    facet.id = facet_id
    facet.type = facet_type
    facet.data = facet_data.duplicate_deep()
    return facet

## Converts a [FacetResource] to a [Dictionary].
## [br]
## [br]
## [b]Returns:[/b] A [Dictionary] representation of the [FacetResource].
func to_dict() -> Dictionary:
    return {
        "id": id,
        "type": type,
        "data": data
    }

## Gets the value of a key in the facet's data.
## [br]
## [br]
## [param key]: The key to get the value of.
## [br]
## [param default]: The default value to return if the key is not found.
## [br]
## [br]
## [b]Returns:[/b] The value of the key, or the default value if the key is not found.
func get_value(key: String, default = null) -> Variant:
    return data.get(key, default)
