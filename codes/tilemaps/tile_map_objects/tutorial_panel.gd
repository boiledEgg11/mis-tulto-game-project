extends tutorial_panel
func _input_update():
	$RichTextLabel.text = base_tutorial_text % ["up or w", "Jump"]
