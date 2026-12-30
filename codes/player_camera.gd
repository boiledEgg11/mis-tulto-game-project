extends Camera2D
@export var health_ui: Control
func _ready() -> void:
	Autoloads.camera = self
	_zoom_change(1, false)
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
func _zoom_change(zoom_amount:float, mult: bool):
	if mult:
		zoom *= Vector2(zoom_amount, zoom_amount)
	else:
		zoom = Vector2(zoom_amount, zoom_amount)
	$Control2.call_deferred("_camera_zoom_change")
