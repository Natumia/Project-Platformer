extends HitBox


@export var speed: float = 50.0        # Horizontal speed (pixels/sec)
@export var amplitude: float = 20.0     # How tall the wave is
@export var frequency: float = 3.6      # How fast it oscillates

@onready var sprite_2d: Sprite2D = $Sprite2D

@export_range(-1, 1, 2) var direction_axis: float = 1

var time_passed: float = 0.0
var start_y: float


func _ready() -> void:
	# Save the initial y position to oscillate around
	start_y = global_position.y

func _process(delta: float) -> void:
	apply_sprite_flip()
	# Move horizontally
	global_position.x += speed * delta * direction_axis
	# Update time
	time_passed += delta # TODO: I need a cap on time_passed or it can get too big
	# Apply sine wave to Y
	global_position.y = start_y + sin(time_passed * frequency) * amplitude


func apply_sprite_flip() -> void:
	if direction_axis != 0.0:
		if direction_axis > 0.0:
			sprite_2d.flip_h = true
		else:
			sprite_2d.flip_h = false
