extends Button
@onready var has_mouse_entered: bool
func _process(delta: float) -> void:
	has_mouse_entered = get_global_rect().has_point(get_global_mouse_position())
func _get_mouse_state():
	return has_mouse_entered
