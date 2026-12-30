extends Control
var FILE_OPEN = false
func _process(delta: float) -> void:
	if Autoloads.SAVE_SCREEN and FILE_OPEN:
		$BoxContainer2.visible = true
	else:
		$BoxContainer2.visible = false
	if Autoloads.SAVE_SCREEN and not FILE_OPEN:
		$BoxContainer.visible = true
	else:
		$BoxContainer.visible = false
	if Autoloads.SAVE_SCREEN:
		$BoxContainer3.visible = true
	else:
		$BoxContainer3.visible = false
func _camera_zoom_change():
	pass
