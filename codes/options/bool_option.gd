class_name bool_options extends options_base

func _ready() -> void:
	pass
func _on_check_button_pressed() -> void:
	get_parent().call_deferred("_changed_option", display_info[0], $CheckButton.toggled, self)
