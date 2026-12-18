extends Node2D
@export var parent_node: Node2D
func _on_button_pressed() -> void:
	parent_node.call_deferred("_reset", Autoloads.LAST_LOADED)
func _on_button_2_pressed() -> void:
	parent_node.get_parent().call_deferred("_on_home_return_pressed")
