extends PanelContainer
@export var main_parent: Node
@onready var current_input_event: String
@onready var editting: bool = false
func _input(event: InputEvent) -> void:
	if $Container/LineEdit.is_editing():
		current_input_event = event.as_text()
		if current_input_event.ends_with(" Mouse Button"):
			if $Container/Button._get_mouse_state():
				return
		if not current_input_event.begins_with("Mouse motion at position (("):
			print(current_input_event)
			$Container/LineEdit/Label.text = event.as_text()
func _on_line_edit_text_changed(new_text: String) -> void:
	if new_text != " ":
		$Container/LineEdit.text = " "
func _close():
	main_parent.process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
func _on_button_pressed() -> void:
	_close()
