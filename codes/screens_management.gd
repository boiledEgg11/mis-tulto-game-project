extends Node2D
@export var health: Control
@export var camera: Camera2D
@export var parent_node: Node2D
func _ready() -> void:
	Autoloads.maini_screen_scene = self
	$DeathScreen.call_deferred("_variable_set", parent_node, camera)
func _death(file):
	$DeathScreen.call_deferred("_death", file)
func _text_open(text_selected, pause):
	$PanelContainer.call_deferred("_text_open", text_selected, pause)
func _health_bar_update_called(change: String):
	health.call_deferred("_health_ui_update", change)
func _found_enemy(enemy: Node, sprite_path: String):
	$MenuScreen/PanelContainer.call_deferred("_found_enemy", enemy, sprite_path)
func _camera_zoom_change():
	pass
