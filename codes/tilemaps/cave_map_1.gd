extends tile_map_base
func _ready() -> void:
	limit_height = 450
	camera_limits = Vector4(-224, 1200, -128, 350)
	super()

func _on_map_transition_a_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Autoloads.player.call_deferred("_change_map", Autoloads.map_list.test_map_1, 0)
func _move_tiles():
	pass
