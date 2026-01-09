# Skrypt podpięty do Camera2D
extends Camera2D

var random_strength: float = 30.0
var shake_fade: float = 5.0
var rng = RandomNumberGenerator.new()
var current_shake_strength: float = 0.0

func _ready() -> void:
	GlobalSignals.camera_shake.connect(apply_shake)

func apply_shake(strength: float) -> void:
	current_shake_strength = strength

func _process(delta: float) -> void:
	if current_shake_strength > 0:
		current_shake_strength = lerp(current_shake_strength, 0.0, shake_fade * delta)
		offset = get_random_offset()

func get_random_offset() -> Vector2:
	return Vector2(
		rng.randf_range(-current_shake_strength, current_shake_strength),
		rng.randf_range(-current_shake_strength, current_shake_strength)
	)
