extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	#%play_button.grab_focus()

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://intro.scn")

func _on_credits_button_pressed() -> void:
	#get_tree().change_scene_to_file("res://credits.tscn")
	get_tree().quit()
