extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@export var default_stats: Dictionary = {
	"speed": 60,
	"jump": -250,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 60,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy.png",
	"ability_display": "None",
	"ability": "Slimy",
	"species": "Slimy",
	"tag": ["no_recover_usage"]
}
@export var added_entry: Dictionary = {
		"speed": 60,
		"jump": -250,
		"slide": 60,
		"damage_multiplier": -0.8,
		"hitbox": Vector2(15.5, 15.5),
		"air_speed": 60,
		"damage": 1,
		"extra_damage": 5,
		"sprite": "res://assets/placeholders/placeholder_enemy.png",
		"ability_display": "None",
		"ability": "Slimy",
		"species": "Slimy",
		"tag": ["no_recover_usage"]
	}
func _ready() -> void:
	possessable = true
	health = 1
	possess_health = 1
	max_health = 1
	stats.merge(added_entry, true)
	$EnemyArea/CollisionShape2D.disabled = false
func _physics_process(delta: float) -> void:
	if START:
		match stats.individual:
			1:
				print("yay")
				position = Vector2(98, 0)
			2:
				position = Vector2(-20, 0)
			3:
				position = Vector2i(-208, 24)
			_:
				print("none")
				position = Vector2i(0, 0)
		START = false
	move_and_slide()
	if possess_health > 0:
		if state == "stun_jump":
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy.png")
			_stun_jump()
		if hitstopped:
			_hit_lag_management()
		standing = $GroundExistingChecker2.get_overlapping_bodies()
		for body in standing:
				if body.is_in_group("tile_move"):
					position += body.tile_move_value
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if stunned:
			$EnemyArea.remove_from_group("damage")
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_stun.png")
			stun_time -= 0.1
			velocity.x = move_toward(velocity.x, 0, 30)
			if stun_time < 0:
				velocity.y = -200
				$EnemyArea.add_to_group("damage")
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy.png")
				stunned = false
				stun_time = 0
		if not hitstopped:
			if not stunned:
				if not state == "stun_jump":
					if not ground_exist:
						direction *= -1
						ground_exist = true
					_movement()
		_gravity(delta, 1.5)
	if possess_health == -1:
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if not stunned:
		if $LeftCollisionCheck.area_entered:
			if stats.individual == 2 and is_on_floor():
				velocity.y = -250
				position.x -= 6 * direction
			else:
				direction *= -1
func _on_enemy_area_area_entered(area) -> void:
	if area.is_in_group("player_possess_attack"):
		if area.has_meta("knockback"):
			_damage_calculation(area.get_meta("possess_damage"), "possess", area.get_meta("hitstop_time"), true, area.get_meta("knockback"), area)
		else:
			_damage_calculation(area.get_meta("possess_damage"), "possess", area.get_meta("hitstop_time"), false, Vector2(0,0), area)
	else:
		if area.is_in_group("player_attack"):
			print(area.get_meta("damage"))
			if area.has_meta("knockback"):
				_damage_calculation(area.get_meta("damage"), "normal", area.get_meta("hitstop_time"), true, area.get_meta("knockback"), area)
			else:
				_damage_calculation(area.get_meta("damage"), "normal", area.get_meta("hitstop_time"), false, Vector2(0,0), area)
		else:
			if area.is_in_group("player_damaging"):
				if area.has_meta("knockback"):
					_damage_calculation(area.get_meta("damage"), "normal", area.get_meta("hit_lag"), true, area.get_meta("knockback"), area)
				else:
					_damage_calculation(area.get_meta("damage"), "normal", area.get_meta("hit_lag"), false, Vector2(0,0), area)
func _process(_delta: float) -> void:
	if stunned:
		_stun_management()
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE = false
			INVINCIBLE_COUNT = false
			INVINCIBLE_COUNTER = 0
	$LeftCollisionCheck.position.x = 8 * direction
	$GroundExistingChecker.position.x = 9 * direction
	_basic_management()
	_health_management()
	if Autoloads.POSSESS_AMOUNT != 1 and POSSESSED:
		_possess_end()
		Autoloads.player.velocity = Vector2(0, 0)
		$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_stun.png")
func _on_ground_existing_checker_body_exited(body: Node2D) -> void:
	if stats.individual == 3:
		if body.is_in_group("tile") and is_on_floor():
				ground_exist = false
func _on_ground_existing_checker_body_entered(body: Node2D) -> void:
	if stats.individual == 3:
		if body.is_in_group("tile") and is_on_floor():
				ground_exist = true
func _stun_start(time):
	stunned = true
	stun_time = time
