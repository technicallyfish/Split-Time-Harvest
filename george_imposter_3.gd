extends Sprite2D

const TEXTBOX = preload("res://text_box.tscn")

@export var invis_wall: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var npc_interaction_range = %npc_box_3.get_overlapping_bodies()
	for body in npc_interaction_range:
		if (body.name == "Player") and Input.is_action_just_pressed("talk_to_npc"):
			var new_textbox = TEXTBOX.instantiate()
			new_textbox.speaker = 'Not George'
			new_textbox.text = [
				'Hi I\'m George.',
				'Wow you still don\'t believe that I\'m your friend George??',
				'Do you even know George that well?',
				'Prove that you even deserve to find him.',
				'What\'s George\'s favourite colour?',
				'//text orange',
				'I always disliked you.',
				'This doesn\'t change that.'
			]
			
			new_textbox.answered_correctly.connect(_on_answered_correctly)
			
			%TextboxContainer.add_child(new_textbox)
			get_tree().paused = true

func _on_answered_correctly() -> void:
	if invis_wall:
		invis_wall.queue_free() # delete wall
	queue_free() # delete npc
