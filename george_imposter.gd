extends Sprite2D

const TEXTBOX = preload("res://text_box.tscn")

@export var invis_wall: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var npc_interaction_range = %npc_box.get_overlapping_bodies()
	for body in npc_interaction_range:
		if (body.name == "Player") and Input.is_action_just_pressed("talk_to_npc"):
			var new_textbox = TEXTBOX.instantiate()
			new_textbox.speaker = 'George...?'
			new_textbox.text = [
				'Oh you\'ve finally found me.',
				'You don\'t believe that I\'m your friend George?',
				'I bet you haven\'t even talked to all the NPCs.',
				'You have? Prove it.',
				'What\'s George\'s favourite food?',
				'//text potato chips',
				'Hmph.'
			]
			
			new_textbox.answered_correctly.connect(_on_answered_correctly)
			
			%TextboxContainer.add_child(new_textbox)
			get_tree().paused = true

func _on_answered_correctly() -> void:
	if invis_wall:
		invis_wall.queue_free() # delete wall
	queue_free() # delete npc
