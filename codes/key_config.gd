extends Control
func _add_text(name: String, inputs: Array):
	$HSplitContainer/Label.text = name
	for i in inputs:
		var new_input = Button.new()
		new_input.theme = load("res://assets/font/font.res")
		new_input.text = i
		new_input = $HSplitContainer/Tree.create_item()
