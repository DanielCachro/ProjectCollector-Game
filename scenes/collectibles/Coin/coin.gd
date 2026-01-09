extends Area2D

@export var projectile_scene: PackedScene
@export_group("Audio")
@export var sfx_pick: AudioStream

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		call_deferred("spawn_projectile", body.global_position)
		GlobalSignals.camera_shake.emit(5.0)
		SoundManager.play_global_sfx(sfx_pick, global_position)
	
		queue_free()

func spawn_projectile(spawn_pos: Vector2):
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		projectile.global_position = spawn_pos
		get_tree().current_scene.add_child(projectile)
