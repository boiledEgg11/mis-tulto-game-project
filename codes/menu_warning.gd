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
	main_panel.call_deferred("_force_close")
func _on_no_button_pressed() -> void:
	_close()
