### Authored by Dawn2Dusk
class_name User extends RigidBody3D # Rigidbody for access to velocity

## Movement speeds
const MOVE_SPEED: float = 400
const FAST_SPEED: float = 3

## Movement values
var bounds: Vector2 = Vector2(50, 50)
var speed_mult: float = 1

## Every physics tick
## Uses inputs to determine movement
func _physics_process(delta: float) -> void:
	if Globals.in_menu: return
	
	## If moving faster
	speed_mult = FAST_SPEED if Input.is_action_pressed("shift") else 1.0
	
	## Calculate direction
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	## Move the User within bounds
	if direction:
		if (direction.x > 0 and position.x <= bounds.x) or (direction.x < 0 and position.x >= -bounds.x): # Check X bounds
			linear_velocity.x = (direction.x * MOVE_SPEED * delta * speed_mult)
		else:
			linear_velocity.x = 0
		
		if (direction.z > 0 and position.z <= bounds.y) or (direction.z < 0 and position.z >= -bounds.y): # Check Y bounds
			linear_velocity.z = (direction.z * MOVE_SPEED * delta * speed_mult)
		else:
			linear_velocity.z = 0
	else:
		## Stop movement when not moving
		linear_velocity = Vector3(0,0,0)
	
	return
