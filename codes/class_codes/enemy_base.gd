class_name enemy_base extends CharacterBody2D
@export var health: float = 0
@export var max_health: float = 0
@export var possess_health: float = 0
@export var direction: int = 1
@export var START: bool = false
@export var INVINCIBLE: bool = false
@export var POSSESSED: bool = false
@export var standing: Array[Node2D]
@export var ground_exist: bool = true
@onready var INVINCIBLE_COUNT: bool = false
@onready var INVINCIBLE_COUNTER: float = 0
@onready var stunned: bool = false
@onready var stun_time: float = 0
@onready var hitstop_time: float = 0
@onready var hitstopped: bool = false
@onready var previous_velocity: Vector2
@onready var queued_damage: float = 0
@onready var queued_possess_damage: float = 0
@onready var possessable: bool = false
@export var stats: Dictionary
@export var parent: Node
@onready var knockback_direction: float = 0
@onready var defeat_state: int = 0
@export var state: String = "idle"
@export var self_sprite: Sprite2D
@export var self_area: Area2D
@export var sprite_normal: String
@export var sprite_stun: String
enum defeat {
	FALSE,
	QUEUED,
	DEFEATED,
	POSSESS_WAITING
}
func _get_possess():
	return POSSESSED
func _initial_set(area: Area2D, sprite: Sprite2D, normal_sprite: String, stun_sprite: String):
	self_area = area
	self_sprite = sprite
	sprite_normal = normal_sprite
	sprite_stun = stun_sprite
func _movement(speed_multiplier, air_speed_multiplier):
	if is_on_floor():
		velocity.x = stats.speed * direction * speed_multiplier
	else:
		velocity.x = stats.air_speed * direction * air_speed_multiplier
func _gravity(delta, strength):
	velocity += get_gravity() * strength * delta
func _basic_management(sprite):
	if direction < 0:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	if possess_health == 0:
		_possess_start()
	if global_position.y > Autoloads.current_death_height:
		parent.call_deferred("_erase")
func _physics_check(ground_checker):
	standing = ground_checker.get_overlapping_bodies()
	for body in standing:
		if body.is_in_group("tile_move"):
			position += body.tile_move_value
func _possess_end(sprite):
	POSSESSED = false
	state = "possess_released"
	stunned = true
	stun_time = 24
	position = Vector2(0, 0)
	parent.global_position = global_position
	parent.call_deferred("reparent", Autoloads.current_map)
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	velocity.y = -100
	velocity.x = 0
	health = 1
	sprite.visible = true
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
	Autoloads.player.call_deferred("_end_possess")
func _possess_start():
	state = "possessed"
	parent.call_deferred("_possessed")
	Autoloads.POSSESS_AMOUNT += 1
	POSSESSED = true
	Autoloads.player.stats = stats
	Autoloads.POSSESS_ENEMY = self
	possess_health = -1
	Autoloads.PLAYER_POSSESSING = true
	parent.global_position = Autoloads.player.global_position
	position = Vector2(0, 0)
	velocity = Vector2(0, 0)
	parent.call_deferred("reparent", Autoloads.player)
func _damage_calculation(amount: float, type: String, hitstop: float, knockback_present: bool, knockback: Vector2, area: Node2D):
	if area.global_position > global_position:
		knockback_direction = -1
	else:
		knockback_direction = 1
	if not INVINCIBLE:
		if not (hitstopped or knockback_present):
			previous_velocity = velocity
		else:
			previous_velocity = knockback
		velocity = Vector2(0, 0)
		hitstop_time += hitstop
		hitstopped = true
		match type:
			"normal":
				queued_damage += amount
			"possess":
				if possessable:
					queued_possess_damage += amount
				else:
					queued_damage += amount
		if Autoloads.tracked_health == self:
			Autoloads.enemy_health_bar.call_deferred("_per_health_offset", 81 / max_health)
			Autoloads.enemy_health_bar.call_deferred("_queued_damage", queued_damage)
		if queued_damage >= health:
			defeat_state = defeat.QUEUED
		INVINCIBLE_COUNTER = 2
		INVINCIBLE_COUNT = true
		INVINCIBLE = true
func _hit_lag_management():
	velocity = Vector2(0, 0)
	hitstop_time -= 0.1
	if hitstop_time <= 0:
		_hit_lag_end()
func _stun_management(area: Area2D, sprite: Sprite2D, jump: bool, sprite_normal_path: String, sprite_stun_path: String):
			area.remove_from_group("damage")
			sprite.texture = load(sprite_stun_path)
			stun_time -= 0.1
			velocity.x = move_toward(velocity.x, 0, 30)
			if stun_time < 0:
				state = "stun_jumping"
				if jump:
					velocity.y = -200
				area.add_to_group("damage")
				sprite.texture = load(sprite_normal_path)
				stunned = false
				stun_time = 0
func _stun_jump():
	if is_on_floor():
		state = "idle"
func _process_full(sprite: Sprite2D, stun_sprite_path: String, turn_check_area: Area2D, distance: float):
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE = false
			INVINCIBLE_COUNT = false
			INVINCIBLE_COUNTER = 0
	turn_check_area.position.x = distance * direction
	_basic_management(sprite)
	if Autoloads.POSSESS_AMOUNT != 1 and POSSESSED:
		_possess_end(sprite)
		Autoloads.player.velocity = Vector2(0, 0)
		sprite.texture = load(stun_sprite_path)
func _get_found_entry():
	Autoloads.maini_screen_scene.call_deferred("_found_enemy", self, stats.sprite)
func _damage_management(area: Area2D, damage_multiplier : float, possess_damage_multiplier: float):
	if area.is_in_group("player_attack") or area.is_in_group("player_possess_attack"):
		_get_found_entry()
	if area.is_in_group("player_possess_attack"):
		if area.has_meta("knockback"):
			_damage_calculation(area.get_meta("possess_damage") * possess_damage_multiplier, "possess", area.get_meta("hitstop_time"), true, area.get_meta("knockback"), area)
		else:
			_damage_calculation(area.get_meta("possess_damage") * possess_damage_multiplier, "possess", area.get_meta("hitstop_time"), false, Vector2(0,0), area)
	else:
		if area.is_in_group("player_attack"):
			if area.has_meta("knockback"):
				_damage_calculation(area.get_meta("damage") * damage_multiplier, "normal", area.get_meta("hitstop_time"), true, area.get_meta("knockback"), area)
			else:
				_damage_calculation(area.get_meta("damage") * damage_multiplier, "normal", area.get_meta("hitstop_time"), false, Vector2(0,0), area)
		else:
			if area.is_in_group("player_damaging"):
				if "safe_attack" in area:
					if area.safe_attack != self:
						if area.has_meta("knockback"):
							_damage_calculation(area.get_meta("damage") * damage_multiplier, "normal", area.get_meta("hit_lag"), true, area.get_meta("knockback"), area)
						else:
							_damage_calculation(area.get_meta("damage") * damage_multiplier, "normal", area.get_meta("hit_lag"), false, Vector2(0,0), area)
				else:
					if area.has_meta("knockback"):
						_damage_calculation(area.get_meta("damage") * damage_multiplier, "normal", area.get_meta("hit_lag"), true, area.get_meta("knockback"), area)
					else:
						_damage_calculation(area.get_meta("damage") * damage_multiplier, "normal", area.get_meta("hit_lag"), false, Vector2(0,0), area)
func _hit_lag_end():
		hitstopped = false
		velocity = previous_velocity
		health -= queued_damage
		possess_health -= queued_possess_damage
		queued_damage = 0
		queued_possess_damage = 0
		if Autoloads.tracked_health == self:
			Autoloads.enemy_health_bar.call_deferred("_queued_damage", 0)
		if health <= 0:
			defeat_state = defeat.DEFEATED
			self.call_deferred("_defeat")
		if possess_health < 0:
			possessable = 0
