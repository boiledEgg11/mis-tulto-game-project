class_name tile_map_base extends Node2D
@onready var limit_height: float
@onready var camera_limits: Vector4
func _ready() -> void:
	Autoloads.current_death_height = limit_height
	Autoloads.current_camera_limit = camera_limits
