extends Control
@export var main_game_scene: Node
@onready var mode: int = 0
@export var load_bar: TextureProgressBar
@onready var next_parent_node: Node
@onready var tip_timer: float = 0
@onready var load_text_update: float
const load_text_cool: float = 6
@onready var load_text: RichTextLabel = $PanelContainer/VBoxContainer/HBoxContainer/RichTextLabel
@onready var random_num = RandomNumberGenerator.new()
@onready var tip_text_full: Array
@onready var next_scene: Node
@onready var main_menu: Node
const tip_text_time: float = 12
@onready var next_load_scene_path: String
const load_scene_path = "res://scenes/misc/main_game_scene.tscn"
@onready var load_progress: Array = []
@onready var load_screen_needed: bool = true
@onready var show_tutorial: bool
enum modes {
	START,
	LOAD_START,
	INGAME,
	LOAD_BETWEEN,
	NEXT_MAP_LOAD
}
@onready var saved_resource_info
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
	loaded = false
	ResourceLoader.load_threaded_request(load_scene_path)
func _load_finish():
	var loaded_scene: PackedScene = ResourceLoader.load_threaded_get(load_scene_path)
	get_tree().change_scene_to_packed(loaded_scene)
	main_menu.call_deferred("_camera_change", false)
	$PanelContainer.visible = false
	mode = modes.INGAME
func _next_scene_load_finish():
	Autoloads.player.get_tree().paused = false
	var loaded_scene: PackedScene = ResourceLoader.load_threaded_get(next_load_scene_path)
	next_scene = loaded_scene.instantiate()
	next_parent_node.call_thread_safe("add_child", next_scene)
	Autoloads.player.call_thread_safe("_change_map_finish", saved_resource_info[0], saved_resource_info[1], next_scene)
	$PanelContainer.visible = false
	mode = modes.INGAME
#_change_map_finish(next_map, location, added_map):
func _load(path, initial: bool):
	var load_status = ResourceLoader.load_threaded_get_status(path, load_progress)
	print(load_status)
	match load_status:
		ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			breakpoint
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			load_bar.value = load_progress[0] * 100
		ResourceLoader.THREAD_LOAD_LOADED:
			if not loaded:
				loaded = true
				if initial:
					_load_finish()
				else:
					_next_scene_load_finish()
		ResourceLoader.THREAD_LOAD_FAILED:
			breakpoint
		_:
			breakpoint
func _start(temp_var, parent: Node):
	next_parent_node = parent
	main_menu = parent
	match temp_var:
		"new":
			show_tutorial = true
func _start_scene_load(path, reparent_node, resource_info: Array):
	loaded = false
	global_position = Autoloads.camera.global_position + Vector2(-144, -81)
	ResourceLoader.load_threaded_request(path)
	$PanelContainer.visible = true
	saved_resource_info = resource_info
	next_parent_node = reparent_node
	next_load_scene_path = path
	mode = modes.NEXT_MAP_LOAD
func _text_cycle():
				tip_timer -= 0.1
				load_text_update -= 0.1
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
func _process(delta: float) -> void:
		match mode:
			modes.NEXT_MAP_LOAD:
				_text_cycle()
				if next_load_scene_path != null:
					_load(next_load_scene_path, false)
				else:
					breakpoint
			modes.LOAD_START:
				_load(load_scene_path, true)
				_text_cycle()
