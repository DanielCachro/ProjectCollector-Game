extends Node

signal player_life_changed(new_life_amount)
signal boss_life_changed(new_boss_life)
@warning_ignore("unused_signal")
signal boss_activated

var max_player_life: int = 5
var starting_player_life: int = 3
var player_life: int = starting_player_life

var boss_life: int = 270
var starting_boss_life: int = 270

func reset_data() -> void:
	player_life = starting_player_life
	boss_life = starting_boss_life

func increase_health(amount: int) -> void:
	player_life += amount
	
	if player_life > max_player_life:
		player_life = max_player_life
	
	player_life_changed.emit(player_life)

func diminish_health(amount: int) -> void:
	player_life -= amount
	
	player_life_changed.emit(player_life)

func game_over() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/screens/GameOver/game_over.tscn")

func victory() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/screens/victory/victory.tscn")

func reset_scene() -> void:
	if get_tree():
		get_tree().reload_current_scene()
		player_life = starting_player_life
		player_life_changed.emit(player_life)
		boss_life = starting_boss_life

func diminish_boss_health(amount: int) -> void:
	boss_life -= amount
	boss_life_changed.emit(boss_life)
