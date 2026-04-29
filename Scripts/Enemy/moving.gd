extends Enemy


@onready var raycast = $RayCast

@export var max_speed = 18.0
@export var gravity = 92.0

var player_dir = Vector3.ZERO
var dir_speed = Vector3.ZERO
var target_velocity = Vector3.ZERO


func _physics_process(delta: float) -> void:
	
	# Gravity
	if not is_on_floor(): target_velocity.y -= gravity * delta
	else: target_velocity.y = 0
	
	# Direction and directional speed
	player_dir = player.global_position - self.global_position
	dir_speed = max_speed * delta * player_dir.normalized()
	
	# Setting direction
	target_velocity.x = dir_speed.x
	target_velocity.z = dir_speed.z
	
	# Final applying
	velocity = target_velocity
	move_and_slide()
