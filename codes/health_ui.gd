extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func health_ui_update(change: int):
	match change:
		0:
			position = Vector2(58, 58)
		1:
			pass
