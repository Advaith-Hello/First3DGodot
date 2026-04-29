extends RayCast3D


@export var shoot_cooldown = 0.5

var cooldown_timer = 0.0


func _ready() -> void:
	pass


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("player_shoot") and is_colliding():
		
		if cooldown_timer < shoot_cooldown: return
		var collider = get_collider()
		if not collider.is_in_group("Enemy"): return
		var enemy: Enemy = collider
		
		enemy.take_damage(10)
	
	cooldown_timer += delta
