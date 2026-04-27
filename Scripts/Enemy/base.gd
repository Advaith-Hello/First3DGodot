extends CharacterBody3D
class_name Enemy


@export var total_health: float
@export var iframe_cooldown: float

var current_health: float = total_health
var iframe_timer: float = 0.0


func _process(delta: float) -> void:
	iframe_timer += delta


func take_damage(amt: float):
	
	if iframe_timer > iframe_cooldown:
		current_health -= amt
		iframe_timer = 0
	
	if current_health <= 0: death()


func death():
	queue_free()
