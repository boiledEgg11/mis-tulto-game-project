extends PanelContainer
@export var menu_panel: PanelContainer
@export var menu_button: TextureButton
@export var menu_close_button: TextureButton
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
func _option_update():
	Autoloads.changed_options.defeat_screen = $TabContainer/ScrollContainer/VBoxContainer/HSplitContainer/CheckButton.button_pressed
func _process(delta: float) -> void:
	pass
func _appear():
	pass
func _on_texture_button_pressed() -> void:
	menu_close_button.visible = false
	menu_button.visible = true
	get_tree().paused = false
	menu_panel.visible = false
func _on_check_button_toggled(toggled_on: bool) -> void:
	_option_update()
