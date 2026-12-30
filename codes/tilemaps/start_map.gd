extends tile_map_base
func _ready() -> void:
	limit_height = 450
	camera_limits = Vector4(-224, 624, -128, 350)
	super()
