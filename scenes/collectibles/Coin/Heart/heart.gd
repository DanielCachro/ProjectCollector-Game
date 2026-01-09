extends Area2D

@export var projectile_scene: PackedScene
@export var heal_amount: int = 1 
@export_group("Audio")
@export var sfx_pick: AudioStream

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		GameState.increase_health(heal_amount)
		SoundManager.play_global_sfx(sfx_pick, global_position)
		
		queue_free()
