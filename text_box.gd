extends Node2D

var speaker = 'test'
var text = ['line 1','line that needs to be very very very long ','//text test', 'extra line here for fun']
# use //text <answer> for a textbox question

var line = 0
var i = 0
var finished = false
var waiting_for_input = false
var ans

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%SpeakerName.text = speaker
	#%CloseButton.visible = false
	$LineEdit.visible = false
	$SubmitButton.visible = false
	$LineEdit.text_submitted.connect(_on_line_edit_submitted)
	$LineEdit.text_changed.connect(_on_line_edit_changed)
	_line_setup()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if finished or waiting_for_input: 
		return
	
	var cur_line = text[line]
	if not cur_line.begins_with('//text'):
		if i < len(cur_line):
			i += delta * 20
			%Dialogue.text = cur_line.substr(0, int(i))
		else:
			%Dialogue.text = cur_line
			waiting_for_input = true
			if line == len(text) - 1:
				finished = true
				#%CloseButton.visible = true
	
	#if cur_line.substr(0,6) == '//text':
		#$LineEdit.visible = true
		#$SubmitButton.visible = true
		#ans = cur_line.substr(7, -1)
		##print(ans)
	#else:
		#%Dialogue.text = cur_line.substr(0,i)
		#if i <= len(cur_line) * 1.2 + 14: 
			#i += delta * 20
		#else:
			#line += 1
			#if line == len(text):
				#finished = true
				#%CloseButton.visible = true
			#i = 0
			
func _input(event: InputEvent) -> void:
	if $LineEdit.visible:
		return
	
	if event.is_action_pressed("advance_text"):
		get_viewport().set_input_as_handled()
		var cur_line = text[line]
		
		if not waiting_for_input and not cur_line.begins_with('//text'):
			i = len(cur_line)
			%Dialogue.text = cur_line
			waiting_for_input = true
			if line == len(text) - 1:
				finished = true
				#%CloseButton.visible = true
				
		elif finished:
			_on_close()
			
		elif waiting_for_input:
			line += 1
			_line_setup()

func _line_setup() -> void:
	i = 0.0
	waiting_for_input = false
	var cur_line = text[line]
	
	if cur_line.begins_with('//text'):
		$LineEdit.text = ""
		$LineEdit.visible = true
		$SubmitButton.visible = true
		$SubmitButton.disabled = true
		$LineEdit.grab_focus() # Lets the player type immediately
		ans = cur_line.substr(7)

func _on_close() -> void:
	if not is_inside_tree():
		return
	get_tree().paused = false
	queue_free()

func _on_line_edit_submitted(_new_text: String) -> void:
	_on_submit_button_pressed()
	
func _on_line_edit_changed(new_text: String) -> void:
	$SubmitButton.disabled = new_text.strip_edges().is_empty()

func _on_submit_button_pressed() -> void:
	var guess = $LineEdit.text.strip_edges()
	if guess.is_empty():
		return
	
	$SubmitButton.visible = false
	$LineEdit.visible = false
	# replaces the current line to update (keeps current progress + later lines)
	if guess == ans:
		text[line] = "That's correct!"
	else:
		text[line] = "Not quite."
		text.resize(line + 1)
	
	_line_setup()
