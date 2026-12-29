extends Control
@export var main_game_scene: Node
@onready var mode: int = 0
@export var load_bar: TextureProgressBar
@onready var tip_timer: float = 0
@onready var load_text_update: float
const load_text_cool: float = 6
@onready var load_text: RichTextLabel = $PanelContainer/VBoxContainer/HBoxContainer/RichTextLabel
@onready var random_num = RandomNumberGenerator.new()
@onready var tip_text_full: Array
@onready var main_menu: Node
const tip_text_time: float = 12
@export var load_scene_path = "res://scenes/misc/main_game_scene.tscn"
@onready var load_progress: Array = []
@onready var load_screen_needed: bool = false
@onready var show_tutorial: bool
enum modes {
	START,
	LOAD_START,
	INGAME,
	LOAD_BETWEEN
}
@onready var loaded: bool = false
func _get_instantiated_scene(scene: Node):
	main_game_scene = scene
func _ready():
	Autoloads.loading_screen = self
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
	var loaded_scene: PackedScene = ResourceLoader.load_threaded_get(load_scene_path)
	get_tree().change_scene_to_packed(loaded_scene)
	main_menu.call_deferred("_camera_change", false)
	$PanelContainer.visible = false
	mode = modes.INGAME
func _load():
	var load_status = ResourceLoader.load_threaded_get_status(load_scene_path, load_progress)
	match load_status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			load_bar.value = load_progress[0] * 100
		ResourceLoader.THREAD_LOAD_LOADED:
			if not loaded:
				loaded = true
				_load_finish()
		ResourceLoader.THREAD_LOAD_FAILED:
			breakpoint
func _start(temp_var, parent):
	main_menu = parent
	match temp_var:
		"new":
			show_tutorial = true
func _process(delta: float) -> void:
	if load_screen_needed:
		match mode:
			modes.LOAD_START:
				tip_timer -= 0.1
				load_text_update -= 0.1
				_load()
				if load_text_update <= 0:
					load_text_update = load_text_cool
					match load_text.text:
						"Loading":
							load_text.text = "Loading."
						"Loading.":
							load_text.text = "Loading.."
						"Loading..":
							load_text.text = "Loading..."
						"Loading...":
							load_text.text = "Loading"
						_:
							load_text.text = "Loading"
				if tip_timer <= 0:
					tip_timer = tip_text_time
					$PanelContainer/VBoxContainer/RichTextLabel.text = tip_text_full[random_num.randi_range(0, tip_text_full.size() - 1)]
			modes.INGAME: 
				pass
			_:	
				pass
