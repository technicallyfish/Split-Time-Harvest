extends Sprite2D

const TEXTBOX = preload("res://text_box.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var npc_interaction_range = %npc_box.get_overlapping_bodies()
	for body in npc_interaction_range:
		if (body.name == "Player") and Input.is_action_just_pressed("talk_to_npc"):
			get_tree().change_scene_to_file("res://outro.scn")
			%Player._respawn()
