extends PanelContainer
@export var enemy_name_label: Control
@export var enemy_description: Control
@export var enemy_sprite: Sprite2D
@export var enemy_sprite_background: TextureRect
@onready var sprite_path_string: String = "res://assets/enemy_list_icon/%s.png"
@export var normal_stylebox: StyleBox
@export var boss_stylebox: StyleBox
@export var miniboss_stylebox: StyleBox
#normal;slimy;Slimy;placeholder_enemy;placeholder text;false
func _start(required_array: Array, place_in_array: int):
	print(required_array)
	match required_array[0]:
		"normal":
			remove_theme_stylebox_override("panel")
			add_theme_stylebox_override("panel", normal_stylebox)
		"miniboss":
			remove_theme_stylebox_override("panel")
			add_theme_stylebox_override("panel", miniboss_stylebox)
		"boss":
			remove_theme_stylebox_override("panel")
			add_theme_stylebox_override("panel", boss_stylebox)
	enemy_name_label.text = required_array[2]
	enemy_description.text = required_array[4]
	var load_sprite = sprite_path_string % required_array[3]
	enemy_sprite.texture = load(load_sprite)
	if required_array[5]:
		pass
	else:
		pass
