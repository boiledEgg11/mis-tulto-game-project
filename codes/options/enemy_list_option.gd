extends PanelContainer
@export var enemy_name_label: Control
@export var enemy_description: Control
@export var enemy_sprite: Sprite2D
@export var enemy_sprite_background: PanelContainer
@onready var sprite_path_string: String = "res://assets/enemy_list_icon/%s"
#normal;slimy;Slimy;placeholder_enemy;placeholder text;false
func _start(required_array: Array, place_in_array: int):
	match required_array[0]:
		"normal":
			pass
		"miniboss":
			pass
		"boss":
			pass
	enemy_name_label.text = required_array[2]
	enemy_description.text = required_array[4]
	var load_sprite = sprite_path_string % required_array[3]
	enemy_sprite.texture = load(load_sprite)
	if required_array[5]:
		pass
	else:
		pass
