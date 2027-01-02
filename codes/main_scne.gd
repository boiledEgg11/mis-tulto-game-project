extends Node2D
var save
var save_info
var bodies
var reset = false
var tile_positions
@export var health_bar: TextureProgressBar
@export var ability_bar: TextureProgressBar
@export var enemy_health_bar: TextureProgressBar
@export var health_bar_loss: TextureProgressBar
@export var ability_label: Label
@export var uis: Control
var POSSESS_ENEMY: Node2D
var SAVE_READY = true
var dash_recover_value: int
var health_value: int
@onready var load_file: int
@export var Player: Node2D
@export var player_shape: Node2D
@onready var designated_position_player:Vector2
@onready var stage: int = 0
@onready var enemy_health_count: bool = false
@onready var reset_needed: bool = true
@onready var tracked_enemy_health: Array[float] = [0, 0]
var count_format = "x %s"

func _force_erase():
	$ObjectPlacement.call_deferred("_force_erase")
func _enemy_health_bar_set(max_health, current_health):
	tracked_enemy_health[0] = max_health
	tracked_enemy_health[1] = current_health
	enemy_health_bar.max_value = tracked_enemy_health[0]
	enemy_health_bar.value = tracked_enemy_health[1]
func _process(delta: float) -> void:
	if reset_needed:
		reset_needed = false
		call_thread_safe("_reset", Autoloads.LAST_LOADED)
	if enemy_health_count:
		enemy_health_bar.value = tracked_enemy_health[0]
func _erase_finish():
	call_deferred("_variable_set")
	call_deferred("_load", load_file)
func _reset_calls(file):
	player_shape.disabled = true
	Player.POSSESS_END = false
	_variable_set()
	load_file = file
	_force_erase()
func _reset(file):
	call_thread_safe("_reset_calls", file)
func _sprite_change(object, texture):
	match object:
		"Camera2D/BoxContainer":
			match texture:
				"visible":
					visible = true
		"PlayerHealth":
			match texture:
				"low_health":
					health_bar.texture_over = load("res://assets/sprites/health_bar_border_player_low.png")
					health_bar.tint_progress = Color("ff4d44ff")
					health_bar_loss.tint_progress = Color("ffb9b5")
				"middle_health":
					health_bar.texture_over = load("res://assets/sprites/health_bar_border_player_medium.png")
					health_bar.tint_progress = Color("f1ef00ff")
					health_bar_loss.tint_progress = Color("ffec9cff")
				"high_health":
					health_bar.texture_over = load("res://assets/sprites/health_bar_border_player.png")
					health_bar.tint_progress = Color("a1fe00ff")
					health_bar_loss.tint_progress = Color("dfffc4ff")
		"DashRecover":
			match texture:
				"max_dash":
					ability_bar.texture_over = load("res://assets/sprites/ability_bar_border_player_max.png")
					ability_bar.tint_progress = Color("ffd457")
				"charge_dash":
					ability_bar.texture_over = load("res://assets/sprites/ability_bar_border_player_charging.png")
					ability_bar.tint_progress = Color("ff923f")
				"normal":
					ability_bar.texture_over = load("res://assets/sprites/ability_bar_border_player.png")
					ability_bar.tint_progress = Color("816bfa")
func _erase_enemies():
	$ObjectPlacement._normal_erase()
func _add_enemies(level):
	$ObjectPlacement._read_data(true, level)
func _variable_set():
	Player._variable_fix()
	for i in Autoloads.tile_move.size():
		Autoloads.tile_move[i] = 0
	Player.POSSESS_START = true
	Player.velocity = Vector2(0, 0)
	Player.DASH_LOCK = false
	Player.ABILITY_LOCK = false
	ability_bar.value = 30
	health_bar.value = 10
func _load(file):
	Autoloads._load_game(file)
	match Autoloads.location[0]:
		"test_1":
			Player._initial_map_addition(Autoloads.map_list.test_map_1, -1)
			Player.position = Vector2i(360, -8)
			designated_position_player = Vector2(360, -8)
		"test_2":
			Player._initial_map_addition(Autoloads.map_list.test_map_1, -1)
			Player.position = Vector2i(1048, -60)
			designated_position_player = Vector2(1048, -60)
		"test_3":
			Player._initial_map_addition(Autoloads.map_list.test_map_2, -1)
			Player.position = Vector2i(-24, 20)
			designated_position_player = Vector2(-24, 20)
		"test_4":
			Player._initial_map_addition(Autoloads.map_list.test_map_2, -1)
			Player.position = Vector2i(-1050, 20)
			designated_position_player = Vector2(-1050, 20)
		"test_5":
			Player._initial_map_addition(Autoloads.map_list.test_map_3, -1)
			Player.position = Vector2(-8, 20)
			designated_position_player = Vector2(-8, 20)
		"test_6":
			Player._initial_map_addition(Autoloads.map_list.test_map_4, -1)
			Player.position = Vector2(0, -28)
			designated_position_player = Vector2(0, -28)
		"test_7":
			Player._initial_map_addition(Autoloads.map_list.test_map_4, -1)
			Player.position = Vector2(-864, -44)
			designated_position_player = Vector2(-864, -44)
		"test_8":
			Player._initial_map_addition(Autoloads.map_list.test_map_5, -1)
			Player.position = Vector2(24, 4)
			designated_position_player = Vector2(24, 4)
		"beginning_cave":
			Player._initial_map_addition(Autoloads.map_list.start_map, -1)
			Player.position = Vector2i(0, 136)
			designated_position_player = Vector2(0, 136)
		"cave_hang_rock":
			Player._initial_map_addition(Autoloads.map_list.cave_1, -1)
			Player.position = Vector2i(72.0, 8)
			designated_position_player = Vector2(72.0, 8)
		_:
			Player._initial_map_addition(Autoloads.map_list.start_map, -1)
			Player.position = Vector2i(0, 0)
			designated_position_player = Vector2(0, 0)
	Player._raid_end()
	$ObjectPlacement.raid = false
	while Player.global_position != designated_position_player:
		pass
	await get_tree().process_frame
	if is_instance_valid(player_shape):
		player_shape.call_deferred("set_disabled", false)
	_enemy_set()
func _enemy_set():
	if Autoloads.ENEMY_POSSESS.species and Autoloads.ENEMY_POSSESS.species != "Tulto":
		match Autoloads.ENEMY_POSSESS.species:
			"Slimy":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy1.tscn").instantiate()
			"Bouncer":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy2.tscn").instantiate()
			"Pyrofighto":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy3.tscn").instantiate()
			"Dropper":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy4.tscn").instantiate()
			"Spinner":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy5.tscn").instantiate()
			"WhistleDasher":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy6.tscn").instantiate()
			"Crystaline":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy7.tscn").instantiate()
			"BladeShooter":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy8.tscn").instantiate()
			"BigSlimy":
				POSSESS_ENEMY = preload("res://scenes/enemy/enemy9.tscn").instantiate()
		add_child.call_deferred(POSSESS_ENEMY)
		if Autoloads.ENEMY_POSSESS.species != null and not Autoloads.ENEMY_POSSESS.species == "none":
			$ObjectPlacement.call_deferred("_character_set", POSSESS_ENEMY, -1)
			POSSESS_ENEMY.child.call_deferred("_stun_start", 480)
			POSSESS_ENEMY.global_position = designated_position_player
		Player.INVINCIBLE = false
	Player.call_deferred("_load_possess_movement")
func _set_data():
	$ObjectPlacement._read_data(false, -1)
func _on_texture_button_pressed() -> void:
	$Camera2D/Control2/Control.FILE_OPEN = true
	SAVE_READY = true
func _open_text(text_selected, pause):
	$Camera2D/TextBox.call_deferred("_text_open", text_selected, pause)
func _on_texture_button_3_pressed() -> void:
	if $Camera2D/Control2/Control._file_open():
		$Camera2D/Control2/Control.FILE_OPEN = false
	else:
		get_tree().paused = false
		Autoloads.SAVE_SCREEN = false
func _on_texture_button_2_pressed() -> void:
	$Camera2D/Control2/Control.FILE_OPEN = true
	SAVE_READY =  false
func _on_texture_button_4_pressed() -> void:
	Autoloads.play_time = Time.get_ticks_msec() - Autoloads.START_TIME + Autoloads.recorded_time
	Autoloads.played_time.hour = int(Autoloads.play_time / 360000)
	Autoloads.played_time.minute = Autoloads.played_time.hour * -60 + int(Autoloads.play_time / 60000)
	print(Autoloads.played_time.hour)
	print(Autoloads.played_time.minute)
	_save_files(1)
func _on_texture_button_5_pressed() -> void:
	Autoloads.play_time = Time.get_ticks_msec() - Autoloads.START_TIME + Autoloads.recorded_time
	Autoloads.played_time.hour = int(Autoloads.play_time / 360000)
	Autoloads.played_time.minute = Autoloads.played_time.hour * -60 + int(Autoloads.play_time / 60000)
	_save_files(2)
func _save_update(file):
		var SAVE_ACCESS_SETTING = FileAccess.open("user://save_reuse.save", FileAccess.WRITE)
		SAVE_ACCESS_SETTING.store_var(Autoloads.changed_options)
		SAVE_ACCESS_SETTING.close()
		var SAVE_ACCESS_1 = FileAccess.open("user://save_1.save", FileAccess.READ)
		var SAVE_ACCESS_2 = FileAccess.open("user://save_2.save", FileAccess.READ)
		var SAVE_ACCESS_3 = FileAccess.open("user://save_3.save", FileAccess.READ)
		await get_tree().process_frame
		var DATA_1 = SAVE_ACCESS_1.get_var()
		var DATA_2 = SAVE_ACCESS_2.get_var()
		var DATA_3 = SAVE_ACCESS_3.get_var()
		DATA_1.hour = int(DATA_1.play_time / 360000)
		DATA_1.minute = int(DATA_1.play_time / 60000 - DATA_1.hour * 60)
		DATA_2.hour = int(DATA_2.play_time / 360000)
		DATA_2.minute = int(DATA_2.play_time / 60000 - DATA_2.hour * 60)
		DATA_3.hour = int(DATA_3.play_time / 360000)
		DATA_3.minute = int(DATA_3.play_time / 60000 - DATA_3.hour * 60)
		var extra_zero = "0%s"
		var extra_extra_zero = "00%s"
		if DATA_1.minute < 10:
			DATA_1.minute  = extra_zero % [DATA_1.minute]
		if DATA_2.minute < 10:
			DATA_2.minute  = extra_zero % [DATA_2.minute]
		if DATA_3.minute < 10:
			DATA_3.minute  = extra_zero % [DATA_3.minute]
		if DATA_1.hour < 10:
			DATA_1.hour = extra_extra_zero % [DATA_1.hour]
		else:
			if DATA_1.hour < 100:
				DATA_1.hour = extra_zero % [DATA_1.hour]
		if DATA_2.hour < 10:
			DATA_2.hour = extra_extra_zero % [DATA_2.hour]
		else:
			if DATA_2.hour < 100:
				DATA_2.hour = extra_zero % [DATA_2.hour]
		if DATA_3.hour < 10:
			DATA_3.hour = extra_extra_zero % [DATA_3.hour]
		else:
			if DATA_3.hour < 100:
				DATA_3.hour = extra_zero % [DATA_3.hour]
		var treasure_amount_1 = 0
		for value in DATA_1.treasure:
			if value:
				treasure_amount_1 += 1
		var treasure_amount_2 = 0
		for value in DATA_2.treasure:
			if value:
				treasure_amount_2 += 1
		var treasure_amount_3 = 0
		for value in DATA_3.treasure:
			if value:
				treasure_amount_3 += 1
		var time_format = "%s:%s"
		var time_1_display = time_format % [DATA_1.hour, DATA_1.minute]
		var time_2_display = time_format % [DATA_2.hour, DATA_2.minute]
		var time_3_display = time_format % [DATA_3.hour, DATA_3.minute]
		$Camera2D/Control2/Control/BoxContainer2/TextureButton4/TextureRect/Label4.text = count_format % treasure_amount_1
		$Camera2D/Control2/Control/BoxContainer2/TextureButton5/TextureRect/Label4.text = count_format % treasure_amount_2
		$Camera2D/Control2/Control/BoxContainer2/TextureButton6/TextureRect/Label4.text = count_format % treasure_amount_3
		$Camera2D/Control2/Control/BoxContainer2/TextureButton4/Label.text = time_1_display
		$Camera2D/Control2/Control/BoxContainer2/TextureButton4/Label2.text = DATA_1.place_display
		$Camera2D/Control2/Control/BoxContainer2/TextureButton4/Label3.text = DATA_1.enemy
		$Camera2D/Control2/Control/BoxContainer2/TextureButton5/Label.text = time_2_display
		$Camera2D/Control2/Control/BoxContainer2/TextureButton5/Label2.text = DATA_2.place_display
		$Camera2D/Control2/Control/BoxContainer2/TextureButton5/Label3.text = DATA_2.enemy
		$Camera2D/Control2/Control/BoxContainer2/TextureButton6/Label.text = time_3_display
		$Camera2D/Control2/Control/BoxContainer2/TextureButton6/Label2.text = DATA_3.place_display
		$Camera2D/Control2/Control/BoxContainer2/TextureButton6/Label3.text = DATA_3.enemy
func _save_files(file):
	if SAVE_READY:
		print("saved!")
		Player.OVERLAPPING_SAVE.call_deferred("_save", Player.stats.species, file, Player)
		_save_update(file)
	if not SAVE_READY:
		_reset(file)
func _on_texture_button_6_pressed() -> void:
	Autoloads.play_time = Time.get_ticks_msec() - Autoloads.START_TIME + Autoloads.recorded_time
	Autoloads.played_time.hour = int(Autoloads.play_time / 360000)
	Autoloads.played_time.minute = Autoloads.played_time.hour * -60 + int(Autoloads.play_time / 60000)
	_save_files(3)
func _player_health(value, setting):
	health_bar.call_deferred("_health_value", value, setting)
func _death():
	$Player.call_deferred("_death")
func _dash_recover(value, setting):
	if setting:
		ability_bar.value = value
	else:
		ability_bar.value += value
func _ability_label(label):
	ability_label.text = label
func _get_dash_recover_value():
	return ability_bar.value
func _get_player_health():
	return health_bar.value

func _raid(map, area):
	$Camera2D.position_smoothing_enabled = true
	match map:
		"test_map_4":
			print("attack!")
			await get_tree().create_timer(0.5).timeout
			$ObjectPlacement._set_enemy("raid_3")
			$ObjectPlacement._raid_area(area)
		"test_map_4_2":
			print("attack!")
			await get_tree().create_timer(0.5).timeout
			$ObjectPlacement._set_enemy("raid_1")
			$ObjectPlacement._raid_area(area)
		"test_map_5":
			print("attack!")
			await get_tree().create_timer(0.5).timeout
			$ObjectPlacement._set_enemy("raid_2")
			$ObjectPlacement._raid_area(area)
func _raid_end():
	$Camera2D.position_smoothing_enabled = false
