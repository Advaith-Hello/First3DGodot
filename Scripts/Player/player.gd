extends CharacterBody3D


@export var mouse_sensitivity = 0.003
@export var controller_sensitivity = 0.08

@export var camera_fov = 100.0
@export var camera_fov_lerp = 0.2
@export var sprint_fov_mul = 1.35

@export var floor_friction = 0.95
@export var air_friction = 0.99

@export var floor_accel = 128.0
@export var air_accel = 32.0

@export var normal_speed = 48.0
@export var sprint_speed = 196.0

@export var gravity = 92.0
@export var jump = 64.0
@export var slam = 128.0

@onready var pivot = $Pivot
@onready var camera = $Pivot/Camera
@onready var raycast = $RayCast

var target_velocity = Vector3.ZERO
var is_sprinting = false

var fov_modifier = 1.0
var camera_pitch = 0.0
var current_speed = 0.0

var look_x = 0.0
var look_y = 0.0

var curr_accel = 0.0
var curr_friction = 0.0


# Checks if raycast is on floor
func ray_on_floor() -> bool:
	return raycast.is_colliding()


# Rotates camera
func rotate_camera(change: Vector2, sensitivity: float):
	# Sets and calculates left/right looking
	rotate_y(-change.x * sensitivity)
	# Changes up/down looking
	camera_pitch -= change.y * sensitivity
	# Clamps up/down looking to straight up and straight down
	camera_pitch = clamp(camera_pitch, -PI / 2, PI / 2)
	# Sets the up/down looking
	pivot.rotation.x = camera_pitch


# Handles mouse presses
func _unhandled_input(event: InputEvent) -> void:
	
	# Moves mouse movement to rotate_camera
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_camera(event.relative, mouse_sensitivity)
	
	# Captures mouse on click
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Releases mouse on KEY_ESCAPE
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _ready() -> void:
	# Sets mouse as captured
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	# Makes the player camera the once shown on-screen
	camera.make_current()


func _physics_process(delta: float) -> void:
	
	## Controller looking logic
	
	# Resets look directions
	look_x = 0
	look_y = 0
	
	# Adds look directions based on axis
	look_x += Input.get_action_strength("player_look_right")
	look_x -= Input.get_action_strength("player_look_left")
	look_y += Input.get_action_strength("player_look_down")
	look_y -= Input.get_action_strength("player_look_up")
	
	# Rotates camera based on look_x and look_y
	rotate_camera(Vector2(look_x, look_y), controller_sensitivity)
	
	# Implements gravity
	if not is_on_floor(): target_velocity.y -= gravity * delta
	else: target_velocity.y = 0
	
	## Direction calculations
	
	# Resets direction of movement
	var direction = Vector3.ZERO
	
	# Changes direction based on wasd
	# Uses transform.basis to respect looking direction
	if Input.is_action_pressed("player_move_forward"):
		direction -= transform.basis.z
	if Input.is_action_pressed("player_move_backward"):
		direction += transform.basis.z
	if Input.is_action_pressed("player_move_left"):
		direction -= transform.basis.x
	if Input.is_action_pressed("player_move_right"):
		direction += transform.basis.x
	
	# Normalizes to prevent faster diag movement
	# Sets sprinting off if not pressing any buttons
	if direction != Vector3.ZERO:
		direction = direction.normalized()
	else: is_sprinting = false
	
	## Other major movement mechanaics
	
	# Player jump and slam
	if Input.is_action_just_pressed("player_jump") and ray_on_floor():
		target_velocity.y = jump
	if Input.is_action_just_pressed("player_slam") and not ray_on_floor():
		target_velocity.y -= slam
	
	# Sets sprint to true if shift is pressed
	# Note it uses is_action_pressed
	if Input.is_action_pressed("player_sprint"):
		is_sprinting = true
	
	# Sets sprinting to false if touching a wall
	# A wall is anything with a normal > 0.7
	if is_on_wall(): is_sprinting = false
	
	## Sets speed and fov
	
	# Changes speed and fov variables
	# Based on whether or not you are sprinting
	if is_sprinting:
		current_speed = sprint_speed
		fov_modifier = sprint_fov_mul
	else:
		current_speed = normal_speed
		fov_modifier = 1.0
	
	# Sets desired velocity based on sprinting
	var desired_velocity = direction * current_speed
	
	# Sets camera fov via a lerp to be smooth
	camera.fov = lerp(camera.fov, camera_fov * fov_modifier, camera_fov_lerp)
	
	## Sets target velocity based on direction and speed
	
	# If in air use air acceleration and friction
	# If on ground use ground acceleration and friction
	if ray_on_floor():
		curr_accel = floor_accel
		curr_friction = floor_friction
	else:
		curr_accel = air_accel
		curr_friction = air_friction
	
	# Changes target_velocity based on accel and friction
	target_velocity.x = move_toward(target_velocity.x, desired_velocity.x, curr_accel * delta)
	target_velocity.z = move_toward(target_velocity.z, desired_velocity.z, curr_accel * delta)
	target_velocity.x *= curr_friction
	target_velocity.z *= curr_friction
	
	# Final application of target_velocity
	velocity = target_velocity
	move_and_slide()
