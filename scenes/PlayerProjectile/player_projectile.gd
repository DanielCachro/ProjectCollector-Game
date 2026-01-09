extends Area2D

@export var speed: float = 600.0
@export var damage: int = 10
var target: Node2D = null 

func _ready():
	var bosses = get_tree().get_nodes_in_group("boss")
	if bosses.size() > 0:
		target = bosses[0]

func _process(delta: float) -> void:
	if target:
		# rotate to face the boss via look_at
		look_at(target.global_position)
		
		# move forward in that direction
		var direction = (target.global_position - global_position).normalized()
		position += direction * speed * delta
	else:
		# if boss is dead just destroy self
		queue_free()

func _on_area_entered(area: Area2D):
	if area.is_in_group("boss"): 
		if area.has_method("take_damage"):
			area.take_damage(damage)
		queue_free()
