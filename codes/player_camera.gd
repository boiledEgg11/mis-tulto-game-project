extends Camera2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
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
