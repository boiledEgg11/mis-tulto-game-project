extends Control
@export var main_game_scene: Node
@onready var mode: int = 0
@export var load_bar: TextureProgressBar
@onready var tip_timer: float = 0
@onready var random_num: RandomNumberGenerator
@onready var tip_text_full: Array
@export var resource_load: ResourcePreloader
const tip_text_time: float = 6
enum modes {
	START,
	LOAD_START,
	INGAME,
	LOAD_BETWEEN
}
func _load_tip_text():
	var tip_text_file = FileAccess.open("res://assets/text/texts/tip_text.txt", FileAccess.READ)
	var full_text = tip_text_file.get_as_text()
	tip_text_full = full_text.split("\n")
	tip_text_full.erase("")
	mode = modes.LOAD_START
func _load_start():
	ResourceLoader.load_threaded_request("res://scenes/misc/main_game_scene.tscn")
func _load_finish():
	mode = modes.INGAME
	$PanelContainer.visible = false
	main_game_scene.visible = true
func _process(delta: float) -> void:
	match mode:
		modes.LOAD_START:
			tip_timer -= 0.1
			$PanelContainer/VBoxContainer/TextureProgressBar.value
			if tip_timer <= 0:
				tip_timer = tip_text_time
				$PanelContainer/VBoxContainer/RichTextLabel.text = tip_text_full[random_num.randi_range(0, tip_text_full.size())]
			if load_bar.value >= load_bar.max_value:
				_load_finish()
		modes.INGAME: 
			pass
		_:
			pass
