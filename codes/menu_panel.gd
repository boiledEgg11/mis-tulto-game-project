extends PanelContainer
@export var menu_panel: PanelContainer
@export var menu_button: TextureButton
@export var menu_close_button: TextureButton
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _appear():
	pass
func _on_texture_button_pressed() -> void:
	menu_close_button.visible = false
	menu_button.visible = true
	get_tree().paused = false
	menu_panel.visible = false
