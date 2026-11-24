### Authored by Dawn2Dusk
class_name MusicManager extends Node

## Scene components
@onready var volume_slider: VSlider = $CanvasLayer/Volume/VolumeSlider

## Music players
@export var songs: Array[AudioStreamMP3]
@export var player: AudioStreamPlayer

## Trackers
@export var active_song: int = 0
var playing: bool = false

## Sets audio to be functional
func _ready() -> void:
	AudioServer.set_bus_volume_linear(0, volume_slider.value/100)
	AssetLoader.connect("assets_imported", import_music)

## Detects inputs: filters by hotkeys (set in Project/Project Settings/Input Map)
## Switchboard for music
func _input(_event: InputEvent) -> void:
	if Globals.is_dm and !Globals.in_menu:
		## Switches music based on given key (0-9 + shift/alt)
		if Input.is_action_just_pressed("num") and Input.is_action_pressed("control"):
			if Input.is_physical_key_pressed(KEY_0):
				change_music.rpc(0)
			elif Input.is_physical_key_pressed(KEY_1):
				change_music.rpc(1)
			elif Input.is_physical_key_pressed(KEY_2):
				change_music.rpc(2)
			elif Input.is_physical_key_pressed(KEY_3):
				change_music.rpc(3)
			elif Input.is_physical_key_pressed(KEY_4):
				change_music.rpc(4)
			elif Input.is_physical_key_pressed(KEY_5):
				change_music.rpc(5)
			elif Input.is_physical_key_pressed(KEY_6):
				change_music.rpc(6)
			elif Input.is_physical_key_pressed(KEY_7):
				change_music.rpc(7)
			elif Input.is_physical_key_pressed(KEY_8):
				change_music.rpc(8)
			elif Input.is_physical_key_pressed(KEY_9):
				change_music.rpc(9)
		elif Input.is_action_pressed("alt"):
			if Input.is_physical_key_pressed(KEY_1):
				change_music.rpc(10)
			if Input.is_physical_key_pressed(KEY_2):
				change_music.rpc(11)
			if Input.is_physical_key_pressed(KEY_3):
				change_music.rpc(12)
			if Input.is_physical_key_pressed(KEY_4):
				change_music.rpc(13)
			if Input.is_physical_key_pressed(KEY_5):
				change_music.rpc(14)
			if Input.is_physical_key_pressed(KEY_6):
				change_music.rpc(15)
			if Input.is_physical_key_pressed(KEY_7):
				change_music.rpc(16)
			if Input.is_physical_key_pressed(KEY_8):
				change_music.rpc(17)
			if Input.is_physical_key_pressed(KEY_9):
				change_music.rpc(18)
			if Input.is_physical_key_pressed(KEY_0):
				change_music.rpc(19)


@rpc("any_peer","call_local","reliable") ## Stops the currently playing music and changes it out for new index
func change_music(index: int):
	if songs.size() == 0:
		print("No songs, returning")
		return # No songs in the array
	
	var temp: int = index - 1 # Reduces index to account for array/input offset
	if temp < 0 or temp >= songs.size():
		## Index out of bounds, Stop music
		player.stop()
		playing = false
		return
	
	print("Attempting to play a song ", temp, " for ", multiplayer.get_unique_id())
	
	## Stops the current music
	active_song = temp
	playing = false
	player.stop()
	player.stream = songs[active_song]
	
	## Play new music
	if !playing:
		player.play()
		playing = true

## Change volume on a linear scale (0.0 to 1.0)
func _on_volume_slider_value_changed(value: float) -> void:
	var percent = value/100
	AudioServer.set_bus_volume_linear(0, percent)


func import_music():
	songs.clear()
	songs = AssetLoader.active_audio
