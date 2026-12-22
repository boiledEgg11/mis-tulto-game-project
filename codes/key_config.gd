extends Control
func _add_text(name: String, inputs: Array[String]):
	$Label.text = name
	for i in inputs:
		var new_input = Button.new()
		new_input.theme = load("res://assets/font/font.res")
		new_input.reparent($Tree)
		new_input.text = i
