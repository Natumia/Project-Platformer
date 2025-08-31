extends AudioStreamPlayer
# TODO: Add a fade in and fade out function.
var path = "res://system/music/"


func play_song(song: AudioStream, volume: float = 1.0) -> void:
	if song == null:
		return
	
	volume_db = linear_to_db(volume)
	
	if song != stream:
		set_stream(song)
	
	if playing:
		return
	
	play()
