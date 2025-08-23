extends Node
class_name Health

signal health_changed
signal health_empty
signal health_full

@export var hurt_box: HurtBox

@export var max_health: float = 3.0
@export var start_max_health: bool = true

@export var current_health: float = 1.0:
	set(input):
		current_health = input
		if current_health <= 0.0:
			health_empty.emit()
		elif current_health >= max_health:
			health_full.emit()
		
		current_health = clamp(current_health, 0.0, max_health)
		health_changed.emit(current_health)
		print_rich("[color=green]Health Remaining: [/color]", current_health)


func _ready() -> void:
	if hurt_box:
		hurt_box.connect("area_entered", reduce_health)
	if start_max_health:
		current_health = max_health


func reduce_health(hit_box) -> void:
	if "damage" in hit_box:
		current_health -= hit_box.damage
