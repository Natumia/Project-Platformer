extends CharacterBody2D

@onready var ray_cast_2d: RayCast2D = $RayCast2D

const GRAVITY: float = 200.0

@export var speed: float = 30.0
@export_range(-1, 1, 2) var direction_axis: float = 1

func _physics_process(_delta: float) -> void:
	if ray_cast_2d.is_colliding():
		flip_movement()
	
	velocity.x = speed * direction_axis
	apply_gravity()
	move_and_slide()


func apply_gravity() -> void:
	if not is_on_floor():
		velocity.y = lerp(velocity.y, GRAVITY, 0.05)
		if velocity.y > GRAVITY * 0.95:
			velocity.y = GRAVITY


func flip_movement() -> void:
	direction_axis = -direction_axis
	ray_cast_2d.target_position.x = -ray_cast_2d.target_position.x
