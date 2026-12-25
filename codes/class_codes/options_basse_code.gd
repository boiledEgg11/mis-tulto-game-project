class_name options_base extends Control
enum option_category {
	MISC,
	KEYBINDS,
	OPTIONS
}
@onready var main_refer_node: Control
@export var text_displayed: RichTextLabel
@onready var category: int
@export var input_button: Button
@onready var array_id: int
@onready var display_info: Array = [
	null,
	null,
	null
]
func _start(id: String, display_name: String, initial_value: String, this_category: String, main_node: Control, id_in_array: int):
	array_id = id_in_array
	text_displayed.text = display_name
	main_refer_node = main_node
	match this_category:
		"misc":
			category = option_category.MISC
		"keybinds":
			category = option_category.KEYBINDS
	display_info = [id, display_name, initial_value, category]
