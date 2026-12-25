extends Control
func _health_ui_update(change: String):
	match change:
		"false":
			position = Vector2(0, 50)
			$EnemyHealth.position.y = 16
		"true":
			position = Vector2(0, -80)
			$EnemyHealth.position.y = 0
