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


func ray_on_floor() -> bool:
	return raycast.is_colliding()


func rotate_camera(change: Vector2, sensitivity: float):
	rotate_y(-change.x * sensitivity)
	camera_pitch -= change.y * sensitivity
	camera_pitch = clamp(camera_pitch, -PI / 2, PI / 2)
	pivot.rotation.x = camera_pitch


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			rotate_camera(event.relative, mouse_sensitivity)
	
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camera.make_current()


func _physics_process(delta: float) -> void:
	
	look_x = 0
	look_y = 0
	
	look_x += Input.get_action_strength("player_look_right")
	look_x -= Input.get_action_strength("player_look_left")
	look_y += Input.get_action_strength("player_look_down")
	look_y -= Input.get_action_strength("player_look_up")
	
	rotate_camera(Vector2(look_x, look_y), controller_sensitivity)
	
	var direction = Vector3.ZERO
	
	if Input.is_action_pressed("player_move_forward"):
		direction -= transform.basis.z
	if Input.is_action_pressed("player_move_backward"):
		direction += transform.basis.z
	if Input.is_action_pressed("player_move_left"):
		direction -= transform.basis.x
	if Input.is_action_pressed("player_move_right"):
		direction += transform.basis.x
	
	if direction != Vector3.ZERO:
		direction = direction.normalized()
	else:
		is_sprinting = false
	
	if not is_on_floor():
		target_velocity.y -= gravity * delta
	else:
		target_velocity.y = 0
	
	if Input.is_action_just_pressed("player_jump") and ray_on_floor():
		target_velocity.y = jump
	if Input.is_action_just_pressed("player_slam") and not ray_on_floor():
		target_velocity.y -= slam
	
	if Input.is_action_just_pressed("player_sprint"):
		is_sprinting = true
	
	if is_on_wall(): is_sprinting = false
	
	if is_sprinting:
		current_speed = sprint_speed
		fov_modifier = sprint_fov_mul
	else:
		current_speed = normal_speed
		fov_modifier = 1.0
	
	var desired_velocity = direction * current_speed
	
	if ray_on_floor():
		target_velocity.x = move_toward(target_velocity.x, desired_velocity.x, floor_accel * delta)
		target_velocity.z = move_toward(target_velocity.z, desired_velocity.z, floor_accel * delta)
		target_velocity.x *= floor_friction
		target_velocity.z *= floor_friction
	else:
		target_velocity.x = move_toward(target_velocity.x, desired_velocity.x, air_accel * delta)
		target_velocity.z = move_toward(target_velocity.z, desired_velocity.z, air_accel * delta)
		target_velocity.x *= air_friction
		target_velocity.z *= air_friction
	
	camera.fov = lerp(camera.fov, camera_fov * fov_modifier, camera_fov_lerp)
	
	velocity = target_velocity
	move_and_slide()
