extends CharacterBody2D


enum StateLock {
	MOVE,
	SLAM,
	
}

@onready var raycast_m = $RayCastMiddle
@onready var raycast_l = $RayCastLeft
@onready var raycast_r = $RayCastRight

var move_speed =  450.0
var air_speed  =  600.0

var gravity = 2.0
var jump_speed = -600.0

var preorder_jump_timer = INF
var coyote_jump_timer   = INF

const PREODER_JUMP_COOL = 0.2
const COYOTE_JUMP_COOL  = 0.1

var is_touching_floor = false
var state_lock := StateLock.MOVE


func _physics_process(delta: float) -> void:
	
	var curr_touching_floor = is_currently_touching_floor()
	
	if not curr_touching_floor and is_touching_floor:
		coyote_jump_timer = 0.0
	
	is_touching_floor = curr_touching_floor
	
	preorder_jump_timer += delta
	coyote_jump_timer   += delta
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * gravity * delta
	
	if Input.is_action_just_pressed("player_jump"):
		preorder_jump_timer = 0.0
	
	# Handle jump.
	if (preorder_jump_timer < PREODER_JUMP_COOL and 
		(is_touching_floor or coyote_jump_timer < COYOTE_JUMP_COOL)):
		velocity.y = jump_speed
	
	var direction := Input.get_axis("player_left", "player_right")
	
	if direction:
		var curr_speed = move_speed if is_touching_floor else air_speed
		velocity.x = direction * curr_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
	
	move_and_slide()


func is_currently_touching_floor() -> bool:
	return (
		raycast_m.is_colliding() or 
		raycast_l.is_colliding() or 
		raycast_r.is_colliding()
	)
