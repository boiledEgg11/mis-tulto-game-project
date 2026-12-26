class_name bool_options extends options_base
func _on_check_button_pressed() -> void:
	main_refer_node.call_deferred("_option_button_toggled", display_info[0], self, array_id)
func _start(id: String, display_name: String, initial_value: String, this_category: String, main_node: Control, id_in_array: int):
	super(id, display_name, initial_value, this_category, main_node, id_in_array)
	match initial_value:
		"true":
			input_button.button_pressed = true
		"false":
			input_button.button_pressed = false
	Autoloads.changed_options[id] = input_button.button_pressed
	main_refer_node.call_deferred("_list_stuff_call")
