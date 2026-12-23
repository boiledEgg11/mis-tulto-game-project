extends PanelContainer
@export var main_parent: Node
@onready var current_input_event: String
@onready var newest_event: InputEvent
@onready var currently_tracking_event: StringName
@onready var current_index: int
@onready var current_key_bind: Control
@onready var editting: bool = false
func _input(event: InputEvent) -> void:
	if $Container/LineEdit.is_editing():
		current_input_event = event.as_text()
		if current_input_event.ends_with(" Mouse Button"):
			if $Container/Button._get_mouse_state():
				return
		if not current_input_event.begins_with("Mouse motion at position (("):
			newest_event = event
			$Container/LineEdit/Label.text = event.as_text()
func _add_check_appear(InputNode: Control):
	current_key_bind = InputNode
func _on_line_edit_text_changed(new_text: String) -> void:
	if new_text != " ":
		$Container/LineEdit.text = " "
func _close():
	main_parent.process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
func _on_button_pressed() -> void:
	main_parent.call_deferred("_set_new_input", current_key_bind, newest_event)
	_close()
