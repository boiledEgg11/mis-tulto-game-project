extends PanelContainer
@export var menu_panel: PanelContainer
@export var menu_button: TextureButton
@export var outside_menu_buttons:Container
@onready var list_changes: Dictionary
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	list_changes = Autoloads.changed_options.duplicate()
func _option_update():
	Autoloads.changed_options = list_changes
func _process(delta: float) -> void:
	pass
func _appear():
	pass
func _on_check_button_toggled(toggled_on: bool) -> void:
	list_changes.defeat_screen =  $TabContainer/ScrollContainer/VBoxContainer/HSplitContainer/CheckButton.button_pressed
func _on_update_button_pressed() -> void:
	_option_update()


func _on_menu_close_button_pressed() -> void:
	outside_menu_buttons.visible = false
	outside_menu_buttons.visible = false
	menu_button.visible = true
	get_tree().paused = false
	menu_panel.visible = false
