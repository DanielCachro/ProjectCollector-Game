extends Control


func _on_menu_button_pressed():
	GameState.reset_data()
	get_tree().change_scene_to_file("res://scenes/screens/MainMenu/main_menu.tscn")


func _on_play_again_button_pressed() -> void:
	GameState.reset_data()
	get_tree().change_scene_to_file("res://scenes/game.tscn")
