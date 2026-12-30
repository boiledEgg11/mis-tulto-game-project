extends Camera2D
@export var health_ui: Control
@onready var final_zoom: Vector2
@onready var zoom_speed: float
@onready var zoomed: bool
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
func _zoom_change(zoom_amount:float, mult: bool):
	if mult:
		zoom *= Vector2(zoom_amount, zoom_amount)
	else:
		zoom = Vector2(zoom_amount, zoom_amount)
	$Control2.call_deferred("_camera_zoom_change")
func _slow_zoom_change(zoom_amount: float, mult: bool):
	if mult:
		final_zoom = Vector2(zoom_amount, zoom_amount) * zoom
	else:
		final_zoom = Vector2(zoom_amount, zoom_amount)
	zoom_speed = zoom_amount / 10
	zoomed = true
func _process(delta: float) -> void:
	if zoomed:
		zoom.x = move_toward(zoom.x, final_zoom.x, zoom_speed)
		zoom.y = move_toward(zoom.y, final_zoom.y, zoom_speed)
		if zoom == final_zoom:
			zoomed = false
