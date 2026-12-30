extends Camera2D
@export var health_ui: Control
@onready var final_zoom: Vector2
@onready var zoom_speed: float
@onready var zoomed: bool
func _ready() -> void:
	Autoloads.camera = self
func _camera_position(x_value, y_value, global: bool):
	if global:
		if x_value < Autoloads.current_camera_limit.y and x_value > Autoloads.current_camera_limit.x:
			global_position.x = x_value
		else:
			global_position.x = global_position.x
		if y_value < Autoloads.current_camera_limit.w and y_value > Autoloads.current_camera_limit.z:
			global_position.y = y_value
		else:
			global_position.y = global_position.y
	if not global:
		if x_value < Autoloads.current_camera_limit.y and x_value > Autoloads.current_camera_limit.x:
			position.x = x_value
		else:
			global_position.x = global_position.x
		if y_value < Autoloads.current_camera_limit.w and y_value > Autoloads.current_camera_limit.z:
			position.y = y_value
		else:
			global_position.y = global_position.y
func _zoom_change(zoom_amount:float, mult: bool):
	if mult:
		zoom *= Vector2(zoom_amount, zoom_amount)
	else:
		zoom = Vector2(zoom_amount, zoom_amount)
	$Control2.call_deferred("_camera_zoom_change")
func _slow_zoom_change(zoom_amount: float, mult: bool, set_zoom_speed: float):
	if mult:
		final_zoom = Vector2(zoom_amount, zoom_amount) * zoom
	else:
		final_zoom = Vector2(zoom_amount, zoom_amount)
	if set_zoom_speed == null:
		zoom_speed = zoom_amount / 10
	else:
		zoom_speed = set_zoom_speed
	zoomed = true
func _process(_delta: float) -> void:
	if zoomed:
		zoom.x = move_toward(zoom.x, final_zoom.x, zoom_speed)
		zoom.y = move_toward(zoom.y, final_zoom.y, zoom_speed)
		if zoom == final_zoom:
			zoomed = false
		$Control2.call_deferred("_camera_zoom_change")
		Autoloads.current_map.call_deferred("_zoom_recalculate")
