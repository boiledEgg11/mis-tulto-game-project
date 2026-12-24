class_name bool_options extends options_base

func _on_check_button_pressed() -> void:
	main_refer_node.call_deferred("_changed_option", display_info[0], $CheckButton.toggled, self)
