class_name tutorial_panel extends PanelContainer
@onready var base_tutorial_text: String = "Press %s to %s"
@onready var display_input_format: String = ""
func _ready() -> void:
	call("_input_update")
