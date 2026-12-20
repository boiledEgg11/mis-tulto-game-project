extends TextureButton
@export var menu: Node
@export var menu_outside_buttons: Container
func _process(delta: float) -> void:
	if get_tree().paused:
		visible = false
	else:
		visible = true
func _on_pressed() -> void:
	menu.visible = true
	menu_outside_buttons.visible = true
	menu.call_deferred("_appear")
	get_tree().paused = true
