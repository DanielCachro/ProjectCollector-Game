extends Node

const DEFAULT_PITCH_RANDOMIZATION = 0.1

func play_sfx(stream: AudioStream, parent: Node, pitch_random: float = DEFAULT_PITCH_RANDOMIZATION):
	if stream == null:
		return

	var sfx_player = AudioStreamPlayer2D.new()
	sfx_player.stream = stream
	
	if pitch_random > 0:
		sfx_player.pitch_scale = randf_range(1.0 - pitch_random, 1.0 + pitch_random)
	
	# sfxplayer needs to be added to tree to work correctly
	if parent:
		parent.add_child(sfx_player)
		sfx_player.play()
		
		sfx_player.finished.connect(sfx_player.queue_free)
	else:
		sfx_player.queue_free()

# optional for sounds that should play even after the object has died
func play_global_sfx(stream: AudioStream, position: Vector2, pitch_random: float = DEFAULT_PITCH_RANDOMIZATION):
	if stream == null: return
	
	var sfx_player = AudioStreamPlayer2D.new()
	sfx_player.stream = stream
	sfx_player.global_position = position 
	
	if pitch_random > 0:
		sfx_player.pitch_scale = randf_range(1.0 - pitch_random, 1.0 + pitch_random)
		
	add_child(sfx_player) 
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)
