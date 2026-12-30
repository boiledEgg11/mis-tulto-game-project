extends Control


func _camera_zoom_change():
	scale = Vector2(4, 4) / Autoloads.camera.zoom
