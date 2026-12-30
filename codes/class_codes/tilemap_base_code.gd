class_name tile_map_base extends Node2D
@onready var limit_height: float
@onready var camera_limits: Vector4
func _erase():
	queue_free()
func _ready() -> void:
	Autoloads.current_death_height = limit_height
	Autoloads.current_camera_limit = camera_limits + (Vector4(576, -576, 324, -324) / Vector4(Autoloads.camera.zoom.x, Autoloads.camera.zoom.x, Autoloads.camera.zoom.y, Autoloads.camera.zoom.y))

func _zoom_recalculate():
	Autoloads.current_camera_limit = camera_limits + (Vector4(576, -576, 324, -324) / Vector4(Autoloads.camera.zoom.x, Autoloads.camera.zoom.x, Autoloads.camera.zoom.y, Autoloads.camera.zoom.y))
