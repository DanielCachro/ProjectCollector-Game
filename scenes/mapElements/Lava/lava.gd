extends Area2D


@export var damage_dealt: int = 999

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage_dealt, global_position)
