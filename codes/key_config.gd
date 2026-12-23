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
	if index == 1:
		parent_node.call_deferred("_add_key_bind", self)
func _check_confirmed(index: int):
	var KeyEvent = InputEventKey.new()
	KeyEvent.keycode = int(OS.find_keycode_from_string($OptionButton.get_item_text(index)))
	InputMap.action_erase_event($Label.text, KeyEvent)
	$OptionButton.remove_item(index)
	$OptionButton.select(0)
func _add_input(event: InputEvent):
	$OptionButton.select(0)
	$OptionButton.add_item(event.as_text(), -1)
	InputMap.action_add_event($Label.text, event)
