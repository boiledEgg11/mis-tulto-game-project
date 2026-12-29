extends Camera2D

func _ready() -> void:
	Autoloads.camera = self
func _camera_position(x_value, y_value, global: bool):
	if global:
		if y_value < 100 and y_value > -268:
			global_position = Vector2(x_value, y_value)
		else:
			global_position = Vector2(x_value, global_position.y)
	if not global:
		if y_value < 100 and y_value > -268:
			position = Vector2(x_value, y_value)
		else:
			global_position = Vector2(x_value, global_position.y)
