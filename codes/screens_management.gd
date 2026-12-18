extends Node2D
@export var parent_node: Node2D
@onready var load_file
func _on_button_pressed() -> void:
	parent_node.call_deferred("_reset",load_file)
	$Control.visible = false
	Autoloads.PAUSE = false
func _on_button_2_pressed() -> void:
	parent_node.get_parent().call_deferred("_on_home_return_pressed")
	$Control.visible = false
	Autoloads.PAUSE = false
func _death(file):
	Autoloads.PAUSE = true
	Autoloads.player.global_position = Vector2(0, 0) 
	load_file = file
	$Control.visible = true
