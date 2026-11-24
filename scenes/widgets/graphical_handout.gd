### Authored by Dawn2Dusk
class_name GraphicalHandout extends Control

## Scene nodes
@onready var title: RichTextLabel = $Display/DM/Box/Title
@onready var handout: TextureRect = $Display/Handout
@onready var indicator: ColorRect = $Display/DM/Box/Indicator
@onready var animator: AnimationPlayer = $Animator
@onready var dm: Control = $Display/DM
@onready var dropdown: OptionButton = $Display/DM/Box/Dropdown

@export_category("Resources")
@export var default: Texture
@export var handouts: Array[Handout]

@export_category("Trackers")
var public: bool = false
var local: bool = false
@export var active_handout: int = 0

## Setup
func _ready() -> void:
	AssetLoader.connect("assets_imported", import_handouts)
	title.text = ""
	handout.texture = default
	
	for item: Handout in handouts:
		dropdown.add_item(item.title)
	hide()

## Input events: Pops up on handout, filters by hotkeys (set in Project/Project Settings/Input Map)
func _input(_event: InputEvent) -> void:
	if !Globals.is_dm or Globals.in_menu: return
	
	if Input.is_action_just_pressed("handout"):
		if !dm.visible and multiplayer.is_server(): dm.visible = true
		if Input.is_action_pressed("shift"):
			## Toggle the new handout for everyone
			public = !public
			indicator.visible = public
			if public:
				toggle_display.rpc(true, active_handout)
			else:
				toggle_display.rpc(false, active_handout)
			
		else:
			## Toggle handout for the DM only
			toggle_display(!local, active_handout)


@rpc("any_peer","call_local","reliable")
func toggle_display(toggle: bool, index: int = 0):
	if toggle and !local:
		## Displays the popup
		change_display(index)
		show()
		animator.play("popup")
		local = true
	elif !toggle and local:
		## Hides the popup
		change_display(index)
		animator.play_backwards("popup")
		local = false


@rpc("any_peer","call_local","reliable")
func change_display(index: int):
	if index >= handouts.size(): return # Invalid index
	
	## Sets the new display
	var new_tex: Texture = handouts[index].texture
	var new_title: String = handouts[index].title
	
	handout.texture = new_tex
	title.text = new_title

## Deprecated in favor of dropdown
func _on_line_edit_text_changed(new_text: String) -> void:
	change_display.rpc(new_text.to_int())

## Hides the handout if turned off
func _on_animator_animation_finished(_anim_name: StringName) -> void:
	if !local: hide()

## Changes the displayed handout
func _on_dropdown_item_selected(index: int) -> void:
	active_handout = index
	change_display.rpc(index)

func import_handouts():
	handouts.clear()
	handouts = AssetLoader.active_handouts
	for item: Handout in handouts:
		dropdown.add_item(item.title)
	hide()
