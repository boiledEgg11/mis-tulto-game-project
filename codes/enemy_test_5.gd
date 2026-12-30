extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@onready var non_self_spin: bool = false
@export var default_stats: Dictionary = {
	"speed": 0,
	"jump": -0,
	"slide": 200,
	"damage_multiplier": -0.25,
	"hitbox": Vector2(22, 22),
	"air_speed": 0,
	"damage": 1,
	"extra_damage": 1,
	"sprite": "res://assets/placeholders/placeholder_gear.png",
	"ability_display": "SPIN",
	"ability": "Spinny",
	"species": "Spinny",
	"tag": ["no_recover_usage"]
}
@export var added_entry: Dictionary = {
	"speed": 0,
	"jump": -0,
	"slide": 200,
	"damage_multiplier": -0.25,
	"hitbox": Vector2(22, 22),
	"air_speed": 0,
	"damage": 1,
	"extra_damage": 1,
	"sprite": "res://assets/placeholders/placeholder_gear.png",
	"ability_display": "SPIN",
	"ability": "Spinny",
	"species": "Spinny",
	"tag": ["no_recover_usage", "camera_move"]
}
@export var Initial = Vector2(0, 0)
var test_var: Array
func _ready() -> void:
	stats.merge(added_entry)
	_initial_set($EnemyArea, $Sprite2D, "res://assets/placeholders/placeholder_gear.png", "res://assets/placeholders/placeholder_gear_stun.png")
	health = 1
	max_health = 1
	possessable = true
	possess_health = 1
	$EnemyArea/CollisionShape2D.disabled = false
func _physics_process(_delta: float) -> void:
	if START:
		match stats.individual:
			4:
				non_self_spin = true
				stats.tag.erase("camera_move")
				set_collision_layer_value(1, false)
		Initial = position
		START = false
	move_and_slide()
	if possess_health > 0:
		if hitstopped:
			_hit_lag_management()
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, false, "res://assets/placeholders/placeholder_gear.png", "res://assets/placeholders/placeholder_gear_stun.png")
		if not stunned:
			match stats.individual:
				2:
					Autoloads.tile_move[stats.individual - 1] = -0.5
				3:
					Autoloads.tile_move[stats.individual - 1] = 0
				1:
					Autoloads.tile_move[stats.individual - 1] = 0.5
		if stats.individual == 4:
			if Progressions.progression.raid_2:
				velocity = Vector2(0, -300)
				if global_position.y < -200:
					queue_free()
			else:
				velocity = Vector2(0, 0)
		else:
			velocity = Vector2(0, 0)
		POSSESSED = false
		if not stunned:
			rotation += Autoloads.tile_move[stats.individual - 1] / 5
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
	if possess_health == -1:
		print(velocity)
		velocity = Vector2(0, 0)
		START = false
		if stats.individual == 1:
			Autoloads.CAMERA_LOCATION = Vector2i(816, 64)
		if stats.individual == 2:
			Autoloads.CAMERA_LOCATION = Vector2i(1232, 0)
		if stats.individual == 3:
			Autoloads.CAMERA_LOCATION = Vector2i(600, -104)
		Autoloads.PLAYER_POSITION_X = Initial.x
		Autoloads.PLAYER_POSITION_Y = Initial.y
		position = Initial
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	direction = 1
	$Sprite2D.flip_h = false
func _on_right_collision_check_body_entered(_body: Node2D) -> void:
	direction = -1
	$Sprite2D.flip_h = true
func _on_enemy_area_area_entered(area) -> void:
	_damage_management(area, 0, 1)
func _process(_delta: float) -> void:
	_process_full($Sprite2D, "res://assets/placeholders/placeholder_gear_stun.png", $LeftCollisionCheck, 0)
func _possess_end(sprite):
	POSSESSED = false
	state = "possess_released"
	stunned = true
	stun_time = 12
	position = Vector2(0, 0)
	parent.global_position = global_position
	parent.call_deferred("reparent", Autoloads.current_map)
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	health = 1
	sprite.visible = true
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
	Autoloads.player.call_deferred("_end_possess")
	Autoloads.tile_move[stats.individual - 1] = 0
func _possess_start():
	state = "possessed"
	parent.call_deferred("_possessed")
	Autoloads.POSSESS_AMOUNT += 1
	POSSESSED = true
	Autoloads.player.stats = stats
	Autoloads.POSSESS_ENEMY = self
	possess_health = -1
	Autoloads.PLAYER_POSSESSING = true
	Autoloads.player.global_position = global_position
	Autoloads.player.velocity = Vector2(0, 0)
	position = Vector2(0, 0)
	velocity = Vector2(0, 0)
func _stun_management(area: Area2D, sprite: Sprite2D, jump: bool, sprite_normal_path: String, sprite_stun_path: String):
			sprite.texture = load(sprite_stun_path)
			stun_time -= 0.1
			velocity.x = move_toward(velocity.x, 0, 30)
			if stun_time < 0:
				state = "stun_jumping"
				if jump:
					velocity.y = -200
				sprite.texture = load(sprite_normal_path)
				stunned = false
				stun_time = 0
