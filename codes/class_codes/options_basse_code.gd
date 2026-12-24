class_name options_base extends Control
enum option_category {
	MISC,
	KEYBINDS,
	OPTIONS
}
@export var text_displayed: RichTextLabel
@onready var category: int
@onready var display_info: Array = [
	null,
	null,
	null
]
func _start(id: String, display_name: String, initial_value: String, this_category: String, possible_tabs: Array):
	print(possible_tabs)
	match this_category:
		"misc":
			category = option_category.MISC
			reparent(possible_tabs[0])
		"keybinds":
			category = option_category.KEYBINDS
			reparent(possible_tabs[1])
	display_info = [id, display_name, initial_value, category]
