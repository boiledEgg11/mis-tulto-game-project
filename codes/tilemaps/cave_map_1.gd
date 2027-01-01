extends tile_map_base
func _ready() -> void:
	limit_height = 128
	camera_limits = Vector4(-48, 816, -480, 96)
	super()

func _on_map_transition_a_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Autoloads.player.call_deferred("_change_map", Autoloads.map_list.test_map_1, 1)
func _move_tiles():
	pass
