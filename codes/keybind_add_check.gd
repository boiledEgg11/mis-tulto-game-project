extends PanelContainer
@onready var editting: bool = false
func _process(delta: float) -> void:
	if $Container/LineEdit.is_editing():
		pass
func _on_line_edit_editing_toggled(toggled_on: bool) -> void:
	pass
func _input(event: InputEvent) -> void:
	print("writing")
	if $Container/LineEdit.is_editing():
		$Container/LineEdit.text = Input.to_string()
