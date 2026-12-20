extends Node2D
@export var camera: Camera2D
@export var parent_node: Node2D
func _ready() -> void:
	$DeathScreen.call_deferred("_variable_set", parent_node, camera)
func _death(file):
	$DeathScreen.call_deferred("_death", file)
