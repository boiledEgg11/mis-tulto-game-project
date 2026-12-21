extends TabContainer
@export var menu_panel: PanelContainer
@export var menu_button: TextureButton
@export var outside_menu_buttons:Container
@onready var list_changes: Dictionary
@export var parent: Control
@export var update_button: BaseButton
@export var warning_text: PanelContainer
@onready var updated: bool = false
@onready var pressable: bool = false
@export var tabs: TabContainer
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	list_changes = Autoloads.changed_options.duplicate()
	_options_fix()
func _option_update():
	update_button.disabled = true
	updated = true
	Autoloads.changed_options = list_changes.duplicate( )
func _appear():
	update_button.disabled = true
	updated = true
func _option_changed():
	updated = false
	update_button.disabled = false
func _on_check_button_toggled(toggled_on: bool) -> void:
	_option_changed()
	return
	list_changes.defeat_screen =  $ScrollContainer/VBoxContainer/HSplitContainer/CheckButton.button_pressed
func _on_update_button_pressed() -> void:
	_option_update()
func _options_fix():
	return
	$ScrollContainer/VBoxContainer/HSplitContainer/CheckButton.button_pressed = list_changes.defeat_screen
func _force_close():
	updated = false
	update_button.disabled = true
	list_changes = Autoloads.changed_options.duplicate()
	_options_fix()
	outside_menu_buttons.visible = false
	outside_menu_buttons.visible = false
	menu_button.visible = true
	get_tree().paused = false
	menu_panel.visible = false
func _on_menu_close_button_pressed() -> void:
	if updated:
		update_button.disabled = true
		list_changes = Autoloads.changed_options.duplicate()
		_options_fix()
		outside_menu_buttons.visible = false
		outside_menu_buttons.visible = false
		menu_button.visible = true
		get_tree().paused = false
		menu_panel.visible = false
		updated = false
	else:
		warning_text.visible = true
		call_deferred("_check_screen_show")
func _check_screen_show():
	parent.process_mode = Node.PROCESS_MODE_DISABLED
func _on_tab_container_tab_clicked(tab: int) -> void:
	tabs.get_tab_control(tab).visible = true
func _on_tab_container_tab_button_pressed(tab: int) -> void:
	tabs.get_tab_control(tab).visible = true
