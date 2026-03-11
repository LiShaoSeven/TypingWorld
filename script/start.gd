extends Node

var timing_m = true

func _on_button_button_up() -> void:
	Start.timing_m = true
	get_tree().change_scene_to_file("res://scene/HUD.tscn")

func _on_simple_button_button_up() -> void:
	Start.timing_m = false
	get_tree().change_scene_to_file("res://scene/HUD.tscn")


func _on_quit_button_button_up() -> void:
	get_tree().free()


func _on_sound_button_button_up() -> void:
	get_tree().change_scene_to_file("res://scene/Sounds.tscn")
