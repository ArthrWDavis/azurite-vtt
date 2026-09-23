### Authored by Dawn2Dusk
extends Node

## If the Buffer is running
var waiting: bool = false

## Starts the buffer for [duration] seconds
func wait(duration: float):
	if waiting: return # Only run one at a time
	waiting = true
	await get_tree().create_timer(duration).timeout
	waiting = false
	return
