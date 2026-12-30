extends Node
func _input(event: InputEvent) -> void:
	current_input = event
@onready var current_input
@onready var camera: Camera2D
@onready var ENEMY_POSSESS: Dictionary = {
	"species": null,
	"individual": null
}
@onready var maini_screen_scene: Node2D
@onready var progression: Array = [0]
@export var progression_side = [0, 0]
@export var player: Node2D
@onready var save_points: Array
@export var tile_move: Array[float] = [
	0,
	0,
	0,
	0
]
enum map_list {
	start_map,
	test_map_1,
	test_map_2,
	test_map_3,
	test_map_4,
	test_map_5
}
@onready var loading_screen: Control
@onready var tracked_health: Node
@export var enemy_health_bar: Node
var tiles: Array
var RESET:bool = false
var PLAYER_POSITION_X: float = 0
var PLAYER_POSITION_Y: float = 0
var PLAYER_POSSESSING: bool = false
var PLAYER_POSSESS_STOP: bool = false
var POSSESS_AMOUNT:int = 0
var POSSESS_ENEMY:Node2D
var location
var tile
var SAVE_SCREEN
var PLAYER_ATTACK = false
var move_amount: float = 0
var CAMERA_LOCATION = Vector2i(0, 0)
var PAUSE = false
var LAST_LOADED = 1
var play_time = 0
var recorded_time = 0
@onready var changed_options: Dictionary = {
	"defeat_screen": true,
	"health_position_top": true
}
var is_moving: Array = [
	false,
	false
]
var spin_moving = false
var FOUND_TREASURE = [false, false, false, false, false]
var played_time: Dictionary = {
	"minute": 0,
	"hour": 0
}
var CURRENT_STATE = "home"
@onready var SAVE_STUFF: Dictionary = {
	"place": "none",
	"enemy": "Tulto",
	"enemy_id": 0,
	"play_time": 0,
	"treasure": [false, false, false],
	"progression_stage": {
		"Introduction": false,
		"map_1_box": false,
		"raid_1": false,
		"raid_2": false,
		"raid_3": false
	}
}
var START_TIME: int
@onready var current_death_height: float = 999
@onready var current_camera_limit: Vector4
@onready var center: Node2D
@onready var current_map: Node2D
func _enemy_health():
	pass
func _load_game(file):
	LAST_LOADED = file
	var SAVE_FILE
	if file == 1:
		print("file 1")
		SAVE_FILE = FileAccess.open("user://save_1.save", FileAccess.READ)
	if file == 2:
		print("file 2")
		SAVE_FILE = FileAccess.open("user://save_2.save", FileAccess.READ)
	if file == 3:
		print("file 3")
		SAVE_FILE = FileAccess.open("user://save_3.save", FileAccess.READ)
	var data = SAVE_FILE.get_var()
	SAVE_FILE.close()
	for i in SAVE_STUFF:
		if not data.has(i):
			data.get_or_add(i, false)
			print(i)
	for i in SAVE_STUFF.progression_stage:
		if not data.progression_stage.has(i):
			data.progression_stage.get_or_add(i, false)
			print(data)
	if data.place:
		SAVE_STUFF.place = data.place
	if data.enemy:
		SAVE_STUFF.enemy = data.enemy
	if data.enemy_id:
		SAVE_STUFF.enemy_id = data.enemy_id
	if data.play_time:
		SAVE_STUFF.play_time = data.play_time
	if data.treasure:
		SAVE_STUFF.treasure = data.treasure
	if data.progression_stage:
		SAVE_STUFF.progression_stage = data.progression_stage
	START_TIME = Time.get_ticks_msec()
	location = Autoloads.SAVE_STUFF.place
	ENEMY_POSSESS.species = Autoloads.SAVE_STUFF.enemy
	ENEMY_POSSESS.individual = Autoloads.SAVE_STUFF.enemy_id
	recorded_time = Autoloads.SAVE_STUFF.play_time
	FOUND_TREASURE = Autoloads.SAVE_STUFF.treasure
	print(Autoloads.SAVE_STUFF.progression_stage)
	Progressions.progression = Autoloads.SAVE_STUFF.progression_stage
