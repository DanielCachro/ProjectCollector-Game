class_name Enemy
extends CharacterBody2D

@export var max_health: int = 10
@export var damage_dealt: int = 1
@export var spawn_on_dead: PackedScene
@export var death_animation_duration: float = 0.5

@export_group("Audio")
@export var sfx_hit: AudioStream
@export var sfx_death: AudioStream

var current_health: int
var is_dying: bool = false

func _ready():
	current_health = max_health
	
	if has_node("Hitbox"):
		var hitbox = $Hitbox
		if not hitbox.body_entered.is_connected(_on_hitbox_body_entered):
			hitbox.body_entered.connect(_on_hitbox_body_entered)

func take_damage(amount: int):
	if is_dying:
		return

	current_health -= amount
	
	# pass "self" as the sound source
	SoundManager.play_sfx(sfx_hit, self)
	
	modulate = Color(1, 0, 0)
	var timer = get_tree().create_timer(0.3)
	timer.timeout.connect(func(): if not is_dying: modulate = Color(1, 1, 1))
	
	if current_health <= 0:
		die()

func die():
	is_dying = true
	
	# pass "global_position" to prevent sound from being cut off when the enemy disappears 
	SoundManager.play_global_sfx(sfx_death, global_position)
	
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	if has_node("Hitbox"):
		$Hitbox.set_deferred("monitoring", false)
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "scale", Vector2.ZERO, death_animation_duration)
	
	tween.tween_callback(_on_death_animation_finished)

func _on_death_animation_finished():
	spawn_thing()
	queue_free()

func spawn_thing():
	if spawn_on_dead:
		var thing_instance = spawn_on_dead.instantiate()
		thing_instance.global_position = global_position
		thing_instance.scale = Vector2(1, 1)
		get_parent().call_deferred("add_child", thing_instance)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_dying:
		return
		
	if body.has_method("take_damage"):
		body.take_damage(damage_dealt, global_position)
