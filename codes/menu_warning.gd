extends PanelContainer
@export var main_parent: Control
@export var main_panel: PanelContainer
@onready var current_index: int
@onready var current_bind: Control
func _show():
	pass

func _close():
	main_parent.process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
func _on_yes_button_pressed() -> void:
	_close()
	current_bind.call_deferred("_check_confirmed", current_index)
func _on_no_button_pressed() -> void:
	_close()
func _check_screen_show(index: int, BindNode: Control):
	current_index = index
	current_bind = BindNode
	print(BindNode)

func _on_check_box_pressed(index:int, Node_parent: Control) -> void:
	pass
