extends Control
func _add_text(name: String, inputs: Array):
	$Label.text = name
	for i in inputs:
		$OptionButton.add_item(i)
