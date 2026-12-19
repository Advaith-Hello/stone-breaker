extends CharacterBody2D


enum StateLock {
	MOVE,
	DASH,
}

@onready var raycast_m = $RayCastMiddle
@onready var raycast_l = $RayCastLeft
@onready var raycast_r = $RayCastRight

var normal_gravity  = 2.0
var jumping_gravity = 1.5

var move_speed =  450.0
var air_speed  =  600.0

var jump_speed = -800.0
var cj_speed   = -900.0

var coyote_jump_timer   = INF
var preorder_jump_timer = INF

const COYOTE_JUMP_COOL  = 0.15
const PREODER_JUMP_COOL = 0.25

var is_touching_floor = false
var state := StateLock.MOVE


func _physics_process(delta: float) -> void:
	
	# Timers always tick
	
	preorder_jump_timer += delta
	coyote_jump_timer   += delta
	
	# Resets coyote jump
	
	var curr_touching_floor = is_currently_touching_floor()
	
	if not curr_touching_floor and is_touching_floor:
		coyote_jump_timer = 0.0
	
	is_touching_floor = curr_touching_floor
	
	# Gravity
	
	if not is_on_floor():
		var curr_gravity = (
			jumping_gravity
			if Input.is_action_pressed("player_jump")
			else normal_gravity)
		velocity += get_gravity() * curr_gravity * delta
	
	if state == StateLock.MOVE: # MOVE
		
		# Preorder jump sequence
		
		if Input.is_action_just_pressed("player_jump"):
			preorder_jump_timer = 0.0
		
		if preorder_jump_timer < PREODER_JUMP_COOL:
			if is_touching_floor:
				preorder_jump_timer = INF
				velocity.y = jump_speed
				print("Floor jump")
			elif coyote_jump_timer < COYOTE_JUMP_COOL:
				preorder_jump_timer = INF
				velocity.y = cj_speed
				print("Coyote jump")
		
		# Movement
		
		var direction := Input.get_axis("player_left", "player_right")
		
		if direction:
			var curr_speed = move_speed if is_touching_floor else air_speed
			velocity.x = direction * curr_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
	
	elif state == StateLock.DASH: # DASH
		
		pass
	
	move_and_slide()


func is_currently_touching_floor() -> bool:
	return (
		raycast_m.is_colliding() or
		raycast_l.is_colliding() or
		raycast_r.is_colliding()
	)
