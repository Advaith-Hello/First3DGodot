extends CharacterBody3D
class_name Enemy


@export var total_health: float
@export var iframe_cooldown: float

@onready var current_health: float = total_health

var player: CharacterBody3D
var iframe_timer: float = 0.0


func _ready() -> void:
	print(current_health, "/", total_health)
	if total_health == 0: push_warning("Total health set as 0 for enemy")
	player = get_tree().get_first_node_in_group("Player")
	if not is_instance_valid(player):
		push_error("Player could not be detected during enemy instantiation")


func _process(delta: float) -> void:
	iframe_timer += delta


func take_damage(amt: float):
	
	if iframe_timer > iframe_cooldown:
		current_health -= amt
		iframe_timer = 0
	
	if current_health <= 0: death()


func death():
	queue_free()
