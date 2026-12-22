extends Control
@onready var parent_node: Node
func _add_text(name: String, inputs: Array, parent: Node):
	parent_node = parent
	$Label.text = name
	for i in inputs:
		$OptionButton.add_item(i)
func _on_option_button_item_selected(index: int) -> void:
	if index > 1:
		parent_node.call_deferred("_erase_key_bind_check", index, self)
func _check_confirmed(index: int):
	$OptionButton.remove_item(index)
	$OptionButton.select(0)
