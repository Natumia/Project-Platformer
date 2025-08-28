extends Node
class_name SoundPlayer

@export var loaded_sounds: Array[AudioStream] = []


func play_sound(idx) -> void:
	var new_sound = AudioStreamPlayer.new()
	get_tree().get_root().add_child(new_sound)
	new_sound.finished.connect(new_sound.queue_free)
	
	new_sound.set_stream(loaded_sounds[idx])
	new_sound.play()
