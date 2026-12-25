extends Control
@onready var parent_node: Node
@onready var input_id: String
@onready var self_array_id: int
@onready var complete_text: String = "ID is %s, name is %s, and 1 of inputs are %s"
func _add_text(id: String, name: String, inputs: Array, parent: Node, id_in_array: int):
	print(id_in_array)
	self_array_id = id_in_array
	parent_node = parent
	$Label.text = name
	input_id = id
	for i in inputs:
		var input_show: String =  complete_text % [id, name, i]
		print(input_show)
		$OptionButton.add_item(i)
func _on_option_button_item_selected(index: int) -> void:
	if index > 1:
		parent_node.call_deferred("_erase_key_bind_check", index, self)
	if index == 1:
		parent_node.call_deferred("_add_key_bind", self)
func _check_confirmed(index: int):
	var KeyEvent = InputEventKey.new()
	KeyEvent.keycode = int(OS.find_keycode_from_string($OptionButton.get_item_text(index)))
	InputMap.action_erase_event(input_id, KeyEvent)
	$OptionButton.remove_item(index)
	$OptionButton.select(0)
	parent_node.call_deferred("_key_bind_erase_finish", $OptionButton.get_item_text(index),  self_array_id)
	parent_node.call_deferred("_option_changed")
func _add_input(event: InputEvent):
	$OptionButton.select(0)
	$OptionButton.add_item(event.as_text(), -1)
	InputMap.action_add_event(input_id, event)
	parent_node.call_deferred("_option_changed")
