extends Node

@onready var calm_music_player: AudioStreamPlayer = $CalmMusicPlayer
@onready var boss_music_player: AudioStreamPlayer = $BossMusicPlayer

func _ready() -> void:
	# calm music is playing at start
	if not calm_music_player.playing:
		calm_music_player.play()
	
	GameState.boss_activated.connect(_on_boss_activated)

func _on_boss_activated() -> void:
	change_music_with_fade()

func change_music_with_fade() -> void:
	var tween = create_tween()
	
	boss_music_player.volume_db = -80.0
	boss_music_player.play()
	
	# fade out calm music over 2 seconds
	tween.parallel().tween_property(calm_music_player, "volume_db", -80.0, 2.0)
	
	# fade in boss music to normal volume 
	tween.parallel().tween_property(boss_music_player, "volume_db", -25.0, 2.0)
	
	# stop the calm player after the fade finishes to save resources
	tween.chain().tween_callback(calm_music_player.stop)
