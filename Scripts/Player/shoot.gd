extends RayCast3D


@export var shoot_cooldown = 0.5

var cooldown_timer = 0.0


func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("player_shoot"):
		if cooldown_timer < shoot_cooldown: return
		if is_colliding():
			var collider = get_collider()
			if collider.is_in_group("Enemy"):
				print("Hit")
	
	cooldown_timer += delta
