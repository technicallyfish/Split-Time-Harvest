extends CanvasLayer

const dates = {["00","00","0000"]: "intro", ["10", "22", "4004"]: "level_1", ["01", "30", "2086"]: "level_2", ["11", "15", "2026"]: "level_3", ["13", "32", "2026"]: "level_4"}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%DateLabel.text = "%s/%s/%s" % Global.current_date
	
	%MonthLine.max_length = 2
	%DayLine.max_length = 2
	%YearLine.max_length = 4
	
	%MonthLine.text_submitted.connect(func(_t): _edit_focus(%DayLine))
	%DayLine.text_submitted.connect(func(_t): _edit_focus(%YearLine))
	%YearLine.text_submitted.connect(func(_t): _on_submit_pressed())
	
	%MonthLine.focus_entered.connect(func(): %MonthLine.edit())
	
	%MonthLine.text_changed.connect(func(_t): %Incorrect.visible = false)
	%DayLine.text_changed.connect(func(_t): %Incorrect.visible = false)
	%YearLine.text_changed.connect(func(_t): %Incorrect.visible = false)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _edit_focus(line_edit: LineEdit) -> void:
	line_edit.grab_focus()
	line_edit.edit()

func _open_time_machine() -> void:
	%PopupPanel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	%Incorrect.visible = false
	
	%MonthLine.text = ""
	%DayLine.text = ""
	%YearLine.text = ""
	
	get_tree().paused = true
	%PopupPanel.popup_centered()
	
	await get_tree().process_frame
	%MonthLine.grab_focus()
	
	await %PopupPanel.popup_hide
	get_tree().paused = false

func _on_submit_pressed() -> void:
	var day = %DayLine.text.pad_zeros(2)
	var month = %MonthLine.text.pad_zeros(2)
	var year = %YearLine.text.pad_zeros(4)
	var date = [month, day, year]
	
	if date in dates:
		%PopupPanel.hide()
		print(dates[date])
		Global.current_date = date
		%DateLabel.text = "%s/%s/%s" % date
		get_tree().change_scene_to_file("res://%s.scn" % dates[date])
		%Player._respawn()
	else:
		%Incorrect.visible = true

# auto go to level 1 after intro
func _on_video_stream_player_finished() -> void:
	get_tree().change_scene_to_file("res://intro_tldr.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skip"):
		_on_video_stream_player_finished()
	#Global.current_date = ["10", "22", "4004"]
	#%DateLabel.text = "%s/%s/%s" % Global.current_date
	#get_tree().change_scene_to_file("res://level_1.scn")
