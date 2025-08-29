extends HitBox

@onready var timer: Timer = $Timer
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D

const GRAVITY: float = 200.0

var starting_position: Vector2
@export var jump_height: float = 120.0


func _ready() -> void:
	starting_position = global_position
	jump()


func jump() -> void:
	sprite_2d.flip_v = false
	sprite_2d.frame = 0
	var destination = Vector2(starting_position.x, starting_position.y - jump_height)
	var tween = create_tween()
	tween.finished.connect(has_jumped)
	tween.tween_property(self, "global_position", destination, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set


func has_jumped() -> void:
	audio_stream_player.play()
	sprite_2d.flip_v = true
	sprite_2d.frame = 1
	var tween = create_tween()
	tween.finished.connect(timer.start)
	tween.tween_property(self, "global_position", starting_position, 1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _on_timer_timeout() -> void:
	jump()
