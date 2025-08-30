extends Node
class_name SoundPlayer

@export var loaded_sounds: Array[AudioStream] = []
@export_range(0.0, 1.0, 0.01) var volume: float = 1.0

func play_sound(idx) -> void:
	var new_sound = AudioStreamPlayer.new()
	get_tree().get_root().add_child(new_sound)
	new_sound.finished.connect(new_sound.queue_free)
	new_sound.volume_db = linear_to_db(volume)
	
	new_sound.set_stream(loaded_sounds[idx])
	new_sound.play()
