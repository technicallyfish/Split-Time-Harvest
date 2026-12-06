extends Control

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("advance_text"):
		get_viewport().set_input_as_handled()
		Global.current_date = ["10", "22", "4004"]
		get_tree().change_scene_to_file("res://level_1.scn")
