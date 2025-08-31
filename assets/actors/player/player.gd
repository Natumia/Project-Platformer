extends CharacterBody2D

signal player_died

@onready var sound_player: SoundPlayer = $SoundPlayer

@onready var health: Health = $Health

@onready var hit_box: HitBox = $HitBox

@onready var jump_buffer_ray: RayCast2D = $JumpBufferRay
@onready var coyote_timer: Timer = $CoyoteTimer

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

const GRAVITY: float = 200.0
const MAX_SPEED: float = 100.0
const JUMP_FORCE: float = 380.0

var can_jump: bool = false

@export var can_input: bool = false

func _physics_process(_delta: float) -> void:
	if not can_input:
		return
	
	var input_vector = Input.get_vector("game_left", "game_right", "game_down", "game_up")
	if input_vector != Vector2.ZERO:
		velocity.x = lerp(velocity.x, input_vector.x * MAX_SPEED, 0.1)
		if abs(velocity.x) > 0.0:
			animation_player.play("run")
	else:
		velocity.x = lerp(velocity.x, 0.0, 0.2)
		animation_player.play("idle")
	
	if abs(velocity.x) >= MAX_SPEED * 0.8 and is_on_floor():
		cpu_particles_2d.emitting = true
	else:
		cpu_particles_2d.emitting = false
	
	if abs(velocity.x) < 1.0:
		velocity.x = 0.0
	
	if velocity.y < 0:
		hit_box.set_monitorable(true)
	else:
		hit_box.set_monitorable(false)
	
	apply_sprite_flip()
	
	apply_gravity()
	
	if Input.is_action_just_pressed("game_jump") and can_jump:
		# TEST: Getting it to work.
		await get_tree().create_timer(0.05).timeout
		sound_player.play_sound(0)
		
		can_jump = false
		var jump_timer = get_tree().create_timer(0.050)
		velocity.y = -JUMP_FORCE
		jump_timer.timeout.connect(variable_jump)
	
	move_and_slide()


func variable_jump() -> void:
	if Input.is_action_pressed("game_jump"):
		return
	else:
		velocity.y += 160


func apply_sprite_flip() -> void:
	if velocity.x != 0.0:
		if velocity.x > 0:
			sprite_2d.flip_h = true
		else:
			sprite_2d.flip_h = false


func apply_gravity() -> void:
	if not is_on_floor():
		animation_player.play("jump")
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


func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area is Collectible:
		if area is HealBox:
			health.current_health += area.amount
			print_rich("[color=green]Healed player![/color]")
		area.collect()
		return
	
	sound_player.play_sound(1)
	
	var direction_to_area = global_position.direction_to(area.get_global_position())
	if direction_to_area.x >= 0.0:
		velocity = Vector2(-600, -200)
	else:
		velocity = Vector2(600, -200)


func play_death_animation() -> void:
	animation_player.play("death")
	can_input = false


func defeat_player() -> void:
	player_died.emit() 
