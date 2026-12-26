extends PanelContainer
@onready var saved_array: Array
@onready var self_array_pos: int
@export var enemy_name_label: Control
@export var enemy_description: Control
@export var enemy_sprite: Sprite2D
@export var enemy_sprite_background: PanelContainer
@onready var sprite_path_string: String = "res://assets/enemy_list_icon/%s.png"
@export var normal_stylebox: StyleBox
@export var boss_stylebox: StyleBox
@export var miniboss_stylebox: StyleBox
@export var invalid_stylebox: StyleBox
@onready var parent: Control
#normal;slimy;Slimy;placeholder_enemy;placeholder text;false
func _start(required_array: Array, place_in_array: int, parent_node: Control):
	parent = parent_node
	self_array_pos = place_in_array
	saved_array = required_array
	enemy_sprite.centered = true
	$MarginContainer/VBoxContainer.size_flags_vertical = SIZE_EXPAND_FILL
	if required_array[5] == "true":
		_found()
	else:
		_unfound()
func _found():
	parent.call_deferred("_found_enemy_change_var", self_array_pos, true)
	print("found!")
	match saved_array[0]:
		"normal":
			remove_theme_stylebox_override("panel")
			add_theme_stylebox_override("panel", normal_stylebox)
		"miniboss":
			remove_theme_stylebox_override("panel")
			add_theme_stylebox_override("panel", miniboss_stylebox)
		"boss":
			remove_theme_stylebox_override("panel")
			add_theme_stylebox_override("panel", boss_stylebox)
	enemy_name_label.text = saved_array[2]
	enemy_description.text = saved_array[4]
	var load_sprite = sprite_path_string % saved_array[3]
	enemy_sprite.texture = load(load_sprite)
func _found_check(enemy: Node, sprite_path: String):
	if sprite_path.get_slice("res://assets/placeholders/", 1).get_slice(".png", 0) == saved_array[3]:
		_found()
func _unfound():
	parent.call_deferred("_found_enemy_change_var", self_array_pos, false)
	remove_theme_stylebox_override("panel")
	add_theme_stylebox_override("panel", invalid_stylebox)
	enemy_sprite.texture = load("res://assets/sprites/question_sprite.png")
	enemy_name_label.text = "unknown enemy"
	enemy_description.text = "Find this enemy to get this entry."
