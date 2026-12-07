extends AudioStreamPlayer

var song_started := false

func play_song(song_path: String) -> void:
	var audio = load(song_path)

	if audio == null:
		push_error("Could not load audio: " + song_path)
		return

	stream = audio
	play()
	song_started = true

func get_song_time() -> float:
	if not song_started:
		return 0.0

	return get_playback_position()
