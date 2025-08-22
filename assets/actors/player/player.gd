extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D

@onready var coyote_timer: Timer = $CoyoteTimer
@onready var jump_buffer_ray: RayCast2D = $JumpBufferRay

const GRAVITY: float = 200.0
const MAX_SPEED: float = 100.0
const JUMP_FORCE: float = 360.0

var can_jump: bool = false


func _physics_process(_delta: float) -> void:
	var input_vector = Input.get_vector("game_left", "game_right", "game_up", "game_down")
	
	velocity.x = lerp(velocity.x, input_vector.x * MAX_SPEED, 0.2)
	
	if abs(velocity.x) < 1.0:
		velocity.x = 0.0
	
	apply_sprite_flip()
	
	apply_gravity()
	
	if Input.is_action_just_pressed("game_jump") and can_jump:
		can_jump = false
		velocity.y = -JUMP_FORCE
	
	move_and_slide()


func apply_sprite_flip() -> void:
	if velocity.x != 0.0:
		if velocity.x > 0:
			sprite_2d.flip_h = true
		else:
			sprite_2d.flip_h = false


func apply_gravity() -> void:
	if not is_on_floor():
		if coyote_timer.is_stopped():
			coyote_timer.start()
		velocity.y = lerp(velocity.y, GRAVITY, 0.05)
		if velocity.y > GRAVITY * 0.95:
			velocity.y = GRAVITY
	if jump_buffer_ray.is_colliding():
		coyote_timer.stop()
		can_jump = true


func _on_timer_timeout() -> void:
	if not is_on_floor():
		can_jump = false
