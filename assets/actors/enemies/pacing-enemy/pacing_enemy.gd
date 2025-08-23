extends CharacterBody2D

const GRAVITY: float = 200.0

@export var speed: float = 30.0


func _physics_process(_delta: float) -> void:
	velocity.x = -speed
	apply_gravity()
	print(velocity)
	move_and_slide()


func apply_gravity() -> void:
	if not is_on_floor():
		velocity.y = lerp(velocity.y, GRAVITY, 0.05)
		if velocity.y > GRAVITY * 0.95:
			velocity.y = GRAVITY
