extends PanelContainer
@export var main_parent: Control
@export var main_panel: PanelContainer
@onready var current_index: int
@onready var current_bind: Control
@onready var needed_info: Array
func _show(id: String, node: Container, input_array_id: int):
	needed_info = [id, node, input_array_id]

func _close():
	main_parent.process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
func _on_yes_button_pressed() -> void:
	_close()
	main_panel.call_deferred("_option_button_confirmed", needed_info[0], needed_info[1], needed_info[2])
func _on_no_button_pressed() -> void:
	_close()
