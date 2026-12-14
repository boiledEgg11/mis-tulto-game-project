extends StaticBody2D
var characters: Array[Node2D]
@onready var enemies
@onready var enemies_id
@onready var enemy_types
@onready var file_start_point: int
@onready var current_enemy_amount
@onready var loaded: bool = false
@onready var POSSESS_ENEMY: Node2D
@onready var raid: bool
@onready var raid_enemy: Array[Node2D]
@onready var raid_child: Array[Node2D]
@onready var raid_enemies: Array[bool]
@onready var raid_target: Array[Node2D]
@onready var current_raid_area: Node2D
@onready var saved_character: Node2D
@onready var raid_info: Array
@onready var raid_files: DirAccess
@onready var files: String
@onready var list_files: Array[String]
@onready var raid_path: String = "res://assets/text/raids/%s"
@onready var raid_files_complete: Array[String]
@onready var individual_raid_files: FileAccess
@onready var individual_raid_enemy_undivided: Array[String]
@onready var stored_individual_raid_enemy_undivided: Array[Array]
@onready var individual_raid_enemy_divided: Array[Array]
@onready var individual_raid_enemy_divide
@onready var individual_raid_divide_packed: Array
@onready var per_level_enemy_info: Array
@onready var next_enemy: Node2D
@onready var enemy_info: Array
@onready var next_character_type: String
func _type_set(type: int, id: Node):
	characters.append(id)
func _ready() -> void:
	Autoloads.center = self
func _raid_area(area):
	current_raid_area = area
func raid_end():
	raid = false
	raid_enemy.clear()
	raid_enemies.clear()
	if current_raid_area != null:
		current_raid_area.call_deferred("_raid_end")
func alive_check(alive):
	return alive == true
func _raid_files_check():
	raid_files = DirAccess.open("res://assets/text/raids/")
	var raid_file_full = raid_files.get_files()
	for i in raid_file_full:
		if i.ends_with(".txt"):
			list_files.append(i)
	return list_files
func _raid_files_divide():
	per_level_enemy_info.clear()
	_raid_files_check()
	for i in list_files:
		var full_file = raid_path % i
		raid_files_complete.append(full_file)
	for i in raid_files_complete:
		individual_raid_files = FileAccess.open(i, FileAccess.READ)
		var individual_raid_file_content = individual_raid_files.get_as_text()
		individual_raid_files.close()
		individual_raid_enemy_divide = individual_raid_file_content.split("\n")
		individual_raid_enemy_divide.erase("")
		individual_raid_divide_packed.append(individual_raid_enemy_divide)
	for l in individual_raid_divide_packed.size():
		raid_info.clear()
		for i in individual_raid_divide_packed[l]:
			if i.contains(","):
				enemy_info = i.split(",")
				raid_info.append(enemy_info)
			elif i == "_stop":
				raid_info.append(i)
		print(raid_info)
		per_level_enemy_info.append(raid_info.duplicate())
		print(per_level_enemy_info)
	list_files.clear()
	raid_files_complete.clear()
	individual_raid_divide_packed.clear()
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("4"):
		_read_data(true, "raid_1")
	if raid:
		if raid_enemies.all(alive_check) and raid:
			raid_end()
		for i in range(raid_target.size()):
			if is_instance_valid(raid_enemy[i]):
				if raid_enemy[i].possessed:
					raid_enemies[i] = true
				if not raid_enemy[i].possessed:
					raid_enemies[i] = false
			else:
				raid_enemies[i] = true
func _read_data(start, level):
	_raid_files_divide()
	if start:
		_set_enemy(level)
func _set_enemy(level):
	raid = false
	match  level:
		"raid_1":
			raid = true
			file_start_point = 0
		"raid_2":
			raid = true
			file_start_point = 1
		"raid_3":
			raid = true
			file_start_point = 2
		_: 
			return
	for i in per_level_enemy_info[file_start_point].size():
		if typeof(per_level_enemy_info[file_start_point][i]) ==  TYPE_STRING:
			if per_level_enemy_info[file_start_point][i] == "_stop" or per_level_enemy_info[file_start_point][i] == null:
				break
		next_character_type = "enemy"
		match per_level_enemy_info[file_start_point][i][0]:
			"enemy_1":
				next_enemy = preload("res://scenes/enemy/enemy1.tscn").instantiate()
			"enemy_2":
				next_enemy = preload("res://scenes/enemy/enemy2.tscn").instantiate()
			"enemy_3":
				next_enemy = preload("res://scenes/enemy/enemy3.tscn").instantiate()
			"enemy_4":
				next_enemy = preload("res://scenes/enemy/enemy4.tscn").instantiate()
			"enemy_5":
				next_enemy = preload("res://scenes/enemy/enemy5.tscn").instantiate()
			"enemy_6":
				next_enemy = preload("res://scenes/enemy/enemy6.tscn").instantiate()
			"enemy_7":
				next_enemy = preload("res://scenes/enemy/enemy7.tscn").instantiate()
			"enemy_8":
				next_enemy = preload("res://scenes/enemy/enemy8.tscn").instantiate()
			"enemy_9":
				next_enemy = preload("res://scenes/enemy/enemy9.tscn").instantiate()
			"enemy_10":
				next_enemy = preload("res://scenes/enemy/enemy_10.tscn").instantiate()
			"save":
				next_character_type = "save"
				next_enemy = preload("res://scenes/misc/save.tscn").instantiate()
			"treasure":
				next_character_type = "treasure"
				next_enemy = preload("res://scenes/misc/hidden_stuff.tscn").instantiate()
		owner.add_child.call_deferred(next_enemy)
		match next_character_type:
			"enemy":
				print(int(per_level_enemy_info[file_start_point][i][1]))
				next_enemy.call_deferred("_individual_set", int(per_level_enemy_info[file_start_point][i][1]))
			"save":
				print("placed saves")
				next_enemy.call("_placement", per_level_enemy_info[file_start_point][i][0])
			"treasure":
				print("treasure added")
				next_enemy.call("_placement", per_level_enemy_info[file_start_point][i][0])
		if raid:
			match level:
				"raid_1":
					next_enemy.global_position = Vector2(-1160, -56)
				"raid_2":
					next_enemy.global_position = Vector2(416, 0)
				"raid_3":
					next_enemy.global_position = Vector2(-1160, -56)
			raid_enemy.append(next_enemy)
			raid_enemies.resize(raid_enemy.size())
			for m in raid_enemy:
				raid_target = raid_enemy
		characters.append(next_enemy)
func _force_erase():
	for i in characters.size():
		if is_instance_valid(characters[i]):
			characters[i].call_deferred("_erase")
	characters.clear()
	get_parent().call("_erase_finish")
func _normal_erase():
	for i in characters.size():
		if is_instance_valid(characters[i]):
			if characters[i].call("_get_type") != 0:
				characters[i].call_deferred("_erase")
			else:
				if not characters[i].call("_get_possess"):
					print(characters[i].name)
					characters[i].call_deferred("_erase")
				else:
					saved_character = characters[i]
	characters.clear()
	if saved_character != null:
		characters.append(saved_character)
		saved_character = null
func _force_erase_():
	if loaded:
		print("force erased!")
		for i in range(-1, enemies.size()):
			if i == -1:
				if is_instance_valid(characters[i]):
					characters[i].call_deferred("_erase")
			match enemies[i]:
				"enemy":
					if is_instance_valid(characters[i]):
						characters[i].call_deferred("_erase")
				"save":
					if is_instance_valid(characters[i]):
						characters[i].call_deferred("_erase")
				"treasure":
					if is_instance_valid(characters[i]):
						characters[i].call_deferred("_erase")
		if is_instance_valid(POSSESS_ENEMY):
			POSSESS_ENEMY.call_deferred("_erase")
	get_parent().call_deferred("_erase_finish")
func _erase_enemy():
	if loaded:
		for i in range(-1, enemies.size()):
			if i == -1:
				if is_instance_valid(characters[i]):
						if characters[i].get_child_count() > 0:
							if characters[i].get_child(0, false) != null:
								if characters[i].get_child(0, false).possess_health > 0:
									characters[i].call_deferred("_erase")
			match enemies[i]:
				"enemy":
					if is_instance_valid(characters[i]):
						print("erased!")
						if characters[i].get_child_count() > 0:
							if characters[i].get_child(0, false) != null:
								if characters[i].get_child(0, false).possess_health > 0:
									characters[i].call_deferred("_erase")
				"save":
					if is_instance_valid(characters[i]):
						characters[i].call_deferred("_erase")
				"treasure":
					if is_instance_valid(characters[i]):
						characters[i].call_deferred("_erase")
		if is_instance_valid(POSSESS_ENEMY):
			if POSSESS_ENEMY.get_child_count() > 0:
					if POSSESS_ENEMY.get_child(0, false) != null:
						if POSSESS_ENEMY.get_child(0, false).possess_health > 0:
								POSSESS_ENEMY.call_deferred("_erase")
func _possess_enemy_set(enemy):
	POSSESS_ENEMY = enemy
func _character_set(character: Node2D, id: int):
	characters[id] = character
	characters[id].child.stats.individual = id
