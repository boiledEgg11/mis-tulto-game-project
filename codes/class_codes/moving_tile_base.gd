class_name moving_tile extends tile_map_base
@export var tile_move_value: Vector2
@onready var current_move_direction: Array[bool] = [false, false]
@export var min_max_tile_move_value: Vector4
@onready var initial_position
@export var tile_move_speed: Vector4
func _ready():
	initial_position = global_position
func _move_tile():
	position += tile_move_value
func _direction_fix():
	if initial_position.x + min_max_tile_move_value.x > global_position.x:
		current_move_direction[0] = true
	if initial_position.x + min_max_tile_move_value.y < global_position.x:
		current_move_direction[0] = false
	if initial_position.y + min_max_tile_move_value.x > global_position.y:
		current_move_direction[1] = true
	if initial_position.y + min_max_tile_move_value.w < global_position.y:
		current_move_direction[1] = false
func _tile_movement():
	if current_move_direction[0]:
		tile_move_value.x = tile_move_speed.x
	else:
		tile_move_value.x = tile_move_speed.y
	if current_move_direction[1]:
		tile_move_value.y = tile_move_speed.z
	else:
		tile_move_value.y = tile_move_speed.w
func _physics_process(delta: float) -> void:
	_direction_fix()
	_tile_movement()
