extends Control
@export var main_game_scene: Node
@onready var mode: int = 0
@export var load_bar: TextureProgressBar
@onready var tip_timer: float = 0
@onready var random_num = RandomNumberGenerator.new()
@onready var tip_text_full: Array
const tip_text_time: float = 6
@export var load_scene_path = "res://scenes/misc/main_game_scene.tscn"
@onready var load_progress: Array = []
enum modes {
	START,
	LOAD_START,
	INGAME,
	LOAD_BETWEEN
}
func _ready():
	_load_start()
	_load_tip_text()
func _load_tip_text():
	var tip_text_file = FileAccess.open("res://assets/text/texts/tip_text.txt", FileAccess.READ)
	var full_text = tip_text_file.get_as_text()
	tip_text_full = full_text.split("\n")
	tip_text_full.erase("")
	mode = modes.LOAD_START
func _load_start():
	ResourceLoader.load_threaded_request(load_scene_path)
func _load_finish():
	mode = modes.INGAME
	$PanelContainer.visible = false
	main_game_scene.visible = true
func _load():
	var load_status = ResourceLoader.load_threaded_get_status(load_scene_path, load_progress)
	match load_status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			load_bar.value = load_progress[0] * 100
		ResourceLoader.THREAD_LOAD_LOADED:
			var loaded_scene = ResourceLoader.load_threaded_get(load_scene_path)
			get_tree().change_scene_to_packed(loaded_scene)
func _start(temp_var):
	pass
func _process(delta: float) -> void:
	match mode:
		modes.LOAD_START:
			tip_timer -= 0.1
			_load()
			if tip_timer <= 0:
				tip_timer = tip_text_time
				$PanelContainer/VBoxContainer/RichTextLabel.text = tip_text_full[random_num.randi_range(0, tip_text_full.size() - 1)]
		modes.INGAME: 
			pass
		_:
			pass
