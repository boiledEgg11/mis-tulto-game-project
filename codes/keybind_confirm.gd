extends Button
@onready var has_mouse_entered: bool
func _process(delta: float) -> void:
	if mouse_entered:
		has_mouse_entered = true
		print("has mouse")
	if mouse_exited:
		has_mouse_entered = false
		print("lost mouse")
func _get_mouse_state():
	return has_mouse_entered
