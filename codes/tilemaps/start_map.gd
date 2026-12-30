extends tile_map_base


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	limit_height = 450
	camera_limits = Vector4(-224, -1, -64, 624)
