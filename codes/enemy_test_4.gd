extends CharacterBody2D
@export var direction: int = -1
@export var health: float = 1
@export var possess_health: float = 1
@export var START: bool = false
@export var INVINCIBLE: bool = false
@export var POSSESSED: bool = false
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent: Node2D
@onready var INVINCIBLE_COUNT: bool = false
@onready var INVINCIBLE_COUNTER: float = 0
@export var parent_parent: Node2D
@onready var stunned: bool = false
@onready var stun_time: float = 0
@onready var stun_jumping: bool = false
@onready var hitstopped: bool = false
@onready var hitstop_time: float = 0
@onready var previous_velocity: Vector2
@onready var queued_damage: float = 0
@onready var queued_possess_damage: float = 0
@export var default_stats: Dictionary = {
	"speed": 30,
	"jump": -300,
	"slide": 40,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 120,
	"damage": 1,
	"extra_damage": 1,
	"sprite": "res://assets/placeholders/placeholder_enemy_shoot.png",
	"ability_display": "SHOOT",
	"ability": "Dropper",
	"species": "Dropper",
	"tag": ["charge"]
}
@export var stats: Dictionary = {
	"speed": 30,
	"jump": -300,
	"slide": 40,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 120,
	"damage": 1,
	"extra_damage": 1,
	"sprite": "res://assets/placeholders/placeholder_enemy_shoot.png",
	"ability_display": "SHOOT",
	"ability": "Dropper",
	"species": "Dropper",
	"tag": ["charge"]
}
var CHARGING = false
var initial_y = 0
var WAIT = 0
func _ready() -> void:
	parent_parent = parent.get_parent()
	$EnemyArea/CollisionShape2D.disabled = false
func _charging():
	if possess_health > 0:
		print("shot!")
		var SHOOT_BULLET = preload("res://scenes/projectile/enemy_projectile.tscn").instantiate()
		Autoloads.center.add_child(SHOOT_BULLET)
		SHOOT_BULLET.global_position = global_position
func _physics_process(delta: float) -> void:
	if START:
		match stats.individual:
			1:
				position = Vector2(300, 0)
			2:
				position = Vector2(-640, -80)
			_:
				position = Vector2i(0, 0)
		initial_y = position.y
		START = false
	move_and_slide()
	if possess_health > 0:
		if hitstopped:
			hitstop_time -= 0.1
			velocity = Vector2(0, 0)
			if hitstop_time <= 0:
				hitstopped = false
				velocity = previous_velocity
				health -= queued_damage
				possess_health -= queued_possess_damage
				queued_damage = 0
				queued_possess_damage = 0
		if stunned and not hitstopped:
			$EnemyArea.remove_from_group("damage")
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_shoot_stun.png")
			stun_time -= 0.1
			CHARGING = false
			charge = 0
			velocity.x = move_toward(velocity.x, 0, 30)
			if not is_on_floor():
				velocity += get_gravity() * delta / 3
			if stun_time < 0:
				stun_jumping = true
				velocity.y = -200
				$EnemyArea.add_to_group("damage")
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_shoot.png")
				stunned = false
				stun_time = 0
		var standing = $GroundExistingChecker.get_overlapping_bodies()
		for body in standing:
				if body.is_in_group("tile_move"):
					position += body.tile_move_value
		if position.y > 175:
			queue_free()
		if not hitstopped:
			if stun_jumping:
				velocity += get_gravity() * delta / 3
				if is_on_floor():
					charge += 0.1
				if not is_on_floor():
					charge = 0
				if charge > 0.3:
					charge = 0
					stun_jumping = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		$EnemyTestCollision.disabled = false
		POSSESSED = false
		if not stunned and not stun_jumping and not hitstopped:
			if $RayCast2D.is_colliding():
				CHARGING = true
			if CHARGING:
				charge += 0.1
				if charge > 6:
					_charging()
					charge = 0
					CHARGING = false
			if is_on_floor():
				velocity.y = stats.jump
			if not is_on_floor():
				if position.y > initial_y:
					velocity.y = stats.jump / 4
				if CHARGING:
					velocity.x = direction * stats.air_speed / 4
				else:
					velocity.x = direction * stats.air_speed
			if not is_on_floor():
				velocity += get_gravity() * delta / 12
	if possess_health == -1:
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if not stunned and not stun_jumping:
		direction *= -1
		$Sprite2D.flip_h = false
func _on_enemy_area_area_entered(area) -> void:
	if not INVINCIBLE:
		if not hitstopped:
			previous_velocity = velocity
		if area.is_in_group("player_attack"):
			if not hitstopped:
				queued_damage += area.get_meta("damage")
			hitstop_time = area.get_meta("hitstop_time")
			hitstopped = true
		if area.is_in_group("player_possess_attack"):
			if not hitstopped:
				queued_possess_damage += area.get_meta("possess_damage")
			hitstop_time = area.get_meta("hitstop_time")
			hitstopped = true
		if area.is_in_group("player_damaging"):
			health -= 1
		velocity = Vector2(0, 0)
func _possess_stop() -> void:
	stunned = true
	stun_time = 24
	call_deferred("reparent", parent)
	global_position = Autoloads.player.global_position
	if is_instance_valid(parent):
		parent.call_deferred("_possess_end")
		parent.global_position = global_position
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	velocity.y = -100
	velocity.x = 0
	initial_y = position.y
	health = 1
	$Sprite2D.visible = true
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
	Autoloads.player.call_deferred("_end_possess")
func _process(_delta: float) -> void:
	$LeftCollisionCheck.position.x = direction * 8
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE_COUNT = false
			INVINCIBLE = false
			INVINCIBLE_COUNTER = 0
	if direction > 0:
		$Sprite2D.flip_h = false
	if direction < 0:
		$Sprite2D.flip_h = true
	if Autoloads.POSSESS_AMOUNT != 1 and POSSESSED:
		_possess_stop()
	if health <= 0:
		parent.call_deferred("_erase")
	if possess_health == 0:
		_possess_start()
func _possess_start():
	get_parent().call_deferred("_possessed")
	Autoloads.POSSESS_AMOUNT += 1
	Autoloads.player.stats = stats
	possess_health = -1
	Autoloads.POSSESS_ENEMY = self
	Autoloads.PLAYER_POSSESSING = true
	global_position = Autoloads.player.global_position
	velocity = Vector2(0, 0)
	call_deferred("reparent", Autoloads.player)
func _stun_start(time):
	stunned = true
	stun_time = time
