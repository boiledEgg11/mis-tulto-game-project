class_name options_base extends Control
enum option_category {
	MISC,
	KEYBINDS,
	OPTIONS
}
@onready var category: int
func _start(id: String, display_name: String, initial_value: String, this_category: String, possible_tabs: Array[Node]):
	match this_category:
		"misc":
			category = option_category.MISC
			reparent(possible_tabs[0])
		"keybinds":
			category = option_category.KEYBINDS
			reparent(possible_tabs[1])
