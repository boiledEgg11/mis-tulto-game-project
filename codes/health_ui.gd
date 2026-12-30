extends Control
@onready var default_position: Vector2 = Vector2(0, 50)
func _camera_zoom_change():
	scale = Vector2(4, 4) / Autoloads.camera.zoom
	default_position.y = 200 / Autoloads.camera.zoom.y
func _health_ui_update(change: String):
	match change:
		"false":
			position = default_position
			$EnemyHealth.position.y = 16
		"true":
			position = default_position * Vector2(1, -1.6)
			$EnemyHealth.position.y = 0
