extends object_base
@export var display_name: String
@export var location: String
func _ready() -> void:
	node_type = types.SAVE
	if is_instance_valid(Autoloads.center):
		Autoloads.center.call_deferred("_type_set", node_type, self)
func _erase():
	$Savepoint.call("_erase")
	queue_free()
	print(global_position)
func _save(enemy, file, player):
	Autoloads.SAVE_STUFF = {
		"place": location,
		"place_display": display_name,
		"enemy": player.stats.species,
		"enemy_id": player.stats.individual,
		"play_time": Autoloads.play_time,
		"treasure": Autoloads.FOUND_TREASURE,
		"progression_stage": Progressions.progression
	}
	print(Autoloads.SAVE_STUFF)
	_save_game(file)
func _placement(placement):
	match placement:
		"test_1":
			position = Vector2i(232, 136)
		"test_2":
			position = Vector2i(360, -8)
		"test_3":
			position = Vector2i(1048, -56)
		"test_4":
			position = Vector2(-24, 24)
		"test_5":
			position = Vector2(-1050, 24)
		"test_6":
			position = Vector2(-8, 24)
		"test_7":
			position = Vector2i(0, -24)
		"test_8":
			position = Vector2(-864, -40)
		"test_9":
			position = Vector2(24, 8)
		_:
			queue_free()
	location = placement

func _save_2(file):
	var SAVE_FILE
	if file == 1:
		print("file 1")
		SAVE_FILE = FileAccess.open("user://save_1.save", FileAccess.WRITE)
	if file == 2:
		print("file 2")
		SAVE_FILE = FileAccess.open("user://save_2.save", FileAccess.WRITE)
	if file == 3:
		print("file 3")
		SAVE_FILE = FileAccess.open("user://save_3.save", FileAccess.WRITE)
	SAVE_FILE.store_var(Autoloads.SAVE_STUFF.duplicate())
	print("added!")
	SAVE_FILE.close()
func _save_game(file):
	var SAVE_FILE
	if file == 1:
		SAVE_FILE = FileAccess.open("user://save_1.save", FileAccess.WRITE)
		DirAccess.remove_absolute("user://save_1.save")
	if file == 2:
		SAVE_FILE = FileAccess.open("user://save_2.save", FileAccess.WRITE)
		DirAccess.remove_absolute("user://save_2.save")
	if file == 3:
		SAVE_FILE = FileAccess.open("user://save_3.save", FileAccess.WRITE)
		DirAccess.remove_absolute("user://save_3.save")
	print("removed!")
	_save_2(file)
func _process(delta: float) -> void:
	if Autoloads.RESET:
		queue_free()
	
