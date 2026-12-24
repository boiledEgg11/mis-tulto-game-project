class_name bool_options extends options_base
@onready var input_on: bool
func _on_check_button_pressed() -> void:
	main_refer_node.call_deferred("_changed_option", display_info[0], input_on, self)
func _on_check_button_toggled(toggled_on: bool) -> void:
	input_on = toggled_on
func _start(id: String, display_name: String, initial_value: String, this_category: String, main_node: Control):
	super(id, display_name, initial_value, this_category, main_node)
	match initial_value:
		"true":
			input_button.button_pressed = true
		"false":
			input_button.button_pressed = false
