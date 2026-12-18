extends CharacterBody2D


enum StateLock {
	MOVE,
	SLAM,
}

@onready var raycast_m = $RayCastMiddle
@onready var raycast_l = $RayCastLeft
@onready var raycast_r = $RayCastRight

var gravity = 2.0
var coyote_snap = global_position.y

var move_speed =  450.0
var air_speed  =  600.0

var slam_speed =  1200.0
var jump_speed = -600.0
var sj_speed   = -1200.0

var coyote_jump_timer   = INF
var preorder_jump_timer = INF
var po_slam_jump_timer  = INF
var sj_late_jump_timer  = INF

const COYOTE_JUMP_COOL  = 0.1
const PREODER_JUMP_COOL = 0.2
const PO_SLAM_JUMP_COOL = 0.3
const SJ_LATE_JUMP_COOL = 0.3

var is_touching_floor = false
var state := StateLock.MOVE


func _physics_process(delta: float) -> void:
	
	# Timers always tick
	
	preorder_jump_timer += delta
	coyote_jump_timer   += delta
	po_slam_jump_timer  += delta
	sj_late_jump_timer  += delta
	
	# Resets coyote jump
	
	var curr_touching_floor = is_currently_touching_floor()
	
	if not curr_touching_floor and is_touching_floor:
		coyote_jump_timer = 0.0
	else:
		coyote_snap = global_position.y
	
	is_touching_floor = curr_touching_floor
	
	# Gravity
	
	if not is_on_floor():
		velocity += get_gravity() * gravity * delta
	
	if state == StateLock.MOVE: # MOVE
		
		# Preorder jump sequence
		
		if Input.is_action_just_pressed("player_jump"):
			preorder_jump_timer = 0.0
		
		if (preorder_jump_timer < PREODER_JUMP_COOL and 
			(is_touching_floor or coyote_jump_timer < COYOTE_JUMP_COOL)):
			global_position.y = coyote_snap
			if sj_late_jump_timer < SJ_LATE_JUMP_COOL:
				velocity.y = sj_speed
			else:
				velocity.y = jump_speed
		
		# Movement
		
		var direction := Input.get_axis("player_left", "player_right")
		
		if direction:
			var curr_speed = move_speed if is_touching_floor else air_speed
			velocity.x = direction * curr_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
		
		# Accept bounce
		
		if Input.is_action_just_pressed("player_slam"):
			if not is_touching_floor:
				state = StateLock.SLAM
	
	elif state == StateLock.SLAM: # SLAM
		
		velocity.y = max(velocity.y, slam_speed)
		
		# Preorder jump sequence
		
		if Input.is_action_just_pressed("player_jump"):
			po_slam_jump_timer = 0.0
		
		if po_slam_jump_timer < PO_SLAM_JUMP_COOL and is_touching_floor:
			velocity.y = sj_speed
			state = StateLock.MOVE
		elif is_touching_floor:
			sj_late_jump_timer = 0.0
			state = StateLock.MOVE
	
	move_and_slide()


func is_currently_touching_floor() -> bool:
	return (
		raycast_m.is_colliding() or
		raycast_l.is_colliding() or
		raycast_r.is_colliding()
	)
