extends PanelContainer
@onready var enemy_list_found: Array
@onready var enemy_list: Array
@onready var full_enemy_list_list: Array
@export var menu_tab_list: Array[Node]
@export var menu_panel: PanelContainer
@export var menu_button: TextureButton
@export var outside_menu_buttons:Container
@onready var list_changes: Dictionary
@export var parent: Control
@export var update_button: BaseButton
@export var warning_text: PanelContainer
@onready var updated: bool = false
@onready var pressable: bool = false
@export var update: bool
@export var tabs: TabContainer
@onready var full_control_array: Array = [0, 1, 2]
@onready var saved_info: Array
@onready var controls_list: Array[Array]
@onready var full_controls_list: Array[Array]
@export var key_bind_check: PanelContainer
@export var key_bind_add_check: PanelContainer
@onready var options_list: Array
@onready var full_options_list: Array[Array]
@export var root: Node2D
@export var button_warning: PanelContainer
func _option_button_toggled(id: String, node: Container, input_array_id: int):
	call_deferred("_check_screen_show")
	button_warning.visible = true
	button_warning.call_deferred("_show", id, node, input_array_id)
func _option_button_confirmed(id: String, node: Container, input_array_id: int):
	match id:
		"enable_all_enemy_entry":
			for i in $TabContainer/List/HFlowContainer/GridContainer.get_children():
				i.call_deferred("_found")
		"disable_all_enemy_entry":
			for i in $TabContainer/List/HFlowContainer/GridContainer.get_children():
				i.call_deferred("_unfound")
func _changed_option(id: String, input, node: Container, input_array_id: int):
	_option_changed()
	list_changes[id] = input
	var temp_hold_array = full_options_list[input_array_id]
	temp_hold_array[3] = input
	
func _calls():
	return
	_enemy_list_add()
	_option_add()
	_control_input_add()
	_options_fix()
func _ready() -> void:
	list_changes = Autoloads.changed_options.duplicate()
	call_thread_safe("_calls")
func _list_stuff_call():
	if var_to_str(Autoloads.changed_options.enable_all_enemy_entry) == "true":
		for i in $TabContainer/List/HFlowContainer/GridContainer.get_children():
			i.call_deferred("_found")
	root.call_deferred("_health_bar_update_called", var_to_str(Autoloads.changed_options.health_position_top))
func _option_update():
	update_button.disabled = true
	updated = true
	Autoloads.changed_options = list_changes.duplicate()
	_list_stuff_call()
	_menu_stuff_reassemble()
func _appear():
	update_button.disabled = true
	updated = true
func _option_changed():
	updated = false
	update_button.disabled = false
func _on_update_button_pressed() -> void:
	_option_update()
func _options_fix():
	pass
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
func _set_new_input(tracked_node: Control, event: InputEvent, ):
	tracked_node.call_deferred("_add_input", event)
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
func _control_input_meiosis():
	controls_list.resize(3)
	var get_controls = FileAccess.open("res://assets/text/misc/control.txt", FileAccess.READ)
	var full_control_text = get_controls.get_as_text()
	get_controls.close()
	full_control_array[0] = full_control_text.split("\n")
	full_control_array[0].erase("")
	for i in full_control_array[0]:
		full_control_array[1] = i.split("_next_")
		var temp_array = full_control_array[1]
		full_control_array[2] = temp_array[2].split(",")
		controls_list[0].append(temp_array[0])
		controls_list[1].append(temp_array[1])
		controls_list[2].append(full_control_array[2])
	for i in controls_list[0].size():
		var temp_list = [controls_list[0][i], controls_list[1][i], controls_list[2][i]]
		full_controls_list.append(temp_list)
func _options_meiosis():
	options_list.resize(5)
	var get_options = FileAccess.open("res://assets/text/misc/config_options.txt", FileAccess.READ)
	var full_options_text = get_options.get_as_text()
	get_options.close()
	options_list[0] = full_options_text.split("\n")
	options_list[0].erase("")
	for i in options_list[0]:
		options_list[1] = i.split(";")
		full_options_list.append(options_list[1])
func _option_add():
	_options_meiosis()
	if not FileAccess.file_exists("user://saved_menu_options.save") or update:
		var NEW_FILE = FileAccess.open("user://saved_menu_options.save", FileAccess.WRITE)
		NEW_FILE.store_var(full_options_list)
	else:
		var KEY_FILE = FileAccess.open("user://saved_menu_options.save", FileAccess.READ_WRITE)
		full_options_list = KEY_FILE.get_var()
		KEY_FILE.close()
	for i in full_options_list:
		Autoloads.changed_options.get_or_add(i[0], i[3])
		var new_option:Control
		match i[1]:
			"bool":
				new_option = preload("res://scenes/options/bool_option.tscn").instantiate()
			"button":
				new_option = preload("res://scenes/options/button_option.tscn").instantiate()
			_:
				return
		match i[4]:
			"misc":
				$TabContainer/MiscOptions/VBoxContainer.add_child.call_deferred(new_option)
			"debug":
				$TabContainer/DebugOptions/VBoxContainer.add_child.call_deferred(new_option)
		new_option.call_deferred("_start", i[0], i[2], var_to_str(i[3]), i[4], self, full_options_list.find(i))
func _menu_stuff_reassemble():
	var key_bind_file = FileAccess.open("user://saved_key_config.save", FileAccess.READ_WRITE)
	key_bind_file.store_var(full_controls_list)
	key_bind_file.close()
	var misc_options_file = FileAccess.open("user://saved_menu_options.save", FileAccess.READ_WRITE)
	misc_options_file.store_var(full_options_list)
	misc_options_file.close()
func _control_input_add():
	_control_input_meiosis()
	if not FileAccess.file_exists("user://saved_key_config.save") or update:
		var NEW_FILE = FileAccess.open("user://saved_key_config.save", FileAccess.WRITE)
		NEW_FILE.store_var(full_controls_list)
	else:
		var KEY_FILE = FileAccess.open("user://saved_key_config.save", FileAccess.READ_WRITE)
		full_controls_list = KEY_FILE.get_var()
		KEY_FILE.store_var(full_controls_list)
		KEY_FILE.close()
	for controls in full_controls_list:
		if not InputMap.has_action(controls[0]):
			InputMap.add_action(controls[0])
		for inputs in controls[2]:
			var KeyEvent = InputEventKey.new()
			KeyEvent.keycode = int(OS.find_keycode_from_string(inputs))
			InputMap.action_add_event(controls[0], KeyEvent)
		var new_input = preload("res://scenes/misc/key_config_per_input.tscn").instantiate()
		$TabContainer/Controls/VBoxContainer.add_child.call_deferred(new_input)
		new_input.call_deferred("_add_text", controls[0], controls[1], controls[2], self, full_controls_list.find(controls))
func _key_bind_erase_finish(input: String, index: int):
	full_controls_list[index][2].erase(input)
func _erase_key_bind_check(index: int, node: Control):
	key_bind_check.visible = true
	key_bind_check.call_deferred("_check_screen_show", index, node)
func _add_key_bind(node: Control):
	key_bind_add_check.visible = true
	key_bind_add_check.call_deferred("_add_check_appear", node)
func _enemy_list_meiosis():
	enemy_list.resize(5)
	var read_enemy_list = FileAccess.open("res://assets/text/misc/enemy_listed_info.txt", FileAccess.READ)
	enemy_list[0] = read_enemy_list.get_as_text()
	enemy_list[1] = enemy_list[0].split("\n")
	enemy_list[1].erase("")
	for i in enemy_list[1]:
		enemy_list[2] = i.split(";")
		full_enemy_list_list.append(enemy_list[2])
func _found_enemy_change_var(array_pos: int, found: bool):
	var temp_save = full_enemy_list_list[array_pos]
	temp_save[5] = var_to_str(found)
	full_enemy_list_list[array_pos] = temp_save
	var save_enemy_list = FileAccess.open("user://saved_enemy_list_state.save", FileAccess.WRITE)
	save_enemy_list.store_var(full_enemy_list_list)
	save_enemy_list.close()
func _enemy_list_add():
	_enemy_list_meiosis()
	if not FileAccess.file_exists("user://saved_enemy_list_state.save") or update:
		var add_enemy_list = FileAccess.open("user://saved_enemy_list_state.save", FileAccess.WRITE)
		add_enemy_list.store_var(full_enemy_list_list)
		add_enemy_list.close()
	else:
		var get_enemy_list = FileAccess.open("user://saved_enemy_list_state.save", FileAccess.READ)
		full_enemy_list_list = get_enemy_list.get_var()
		get_enemy_list.close()
	for i in full_enemy_list_list:
		var enemy_list_tab = preload("res://scenes/options/enemy_list.tscn").instantiate()
		$TabContainer/List/HFlowContainer/GridContainer.add_child.call_deferred(enemy_list_tab)
		enemy_list_tab.call_deferred("_start", i, full_enemy_list_list.find(i), self)
#normal;slimy;Slimy;placeholder_enemy;placeholder text;false
func _found_enemy(enemy: Node, sprite_path: String):
	for i in $TabContainer/List/HFlowContainer/GridContainer.get_children():
		i.call_deferred("_found_check", enemy, sprite_path)
