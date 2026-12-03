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
@export var ground_exist: bool = true
@export var charge_type: String = "Normal"
@onready var stunned: bool = false
@onready var stun_time: float = 0
@onready var hitstopped: bool = false
@onready var hitstop_time: float = 0
@onready var previous_velocity: Vector2
@onready var queued_damage: float = 0
@onready var queued_possess_damage: float = 0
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
	"tag": [""]
}
@export var stats: Dictionary = {
	"speed": 0,
	"jump": 0,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 150,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_crystal.png",
	"ability_display": "Beam",
	"ability": "Crystaline",
	"species": "Crystaline",
	"tag": ["charge"]
}
var WALL_EXISTED = false
var CHARGE = 0
var CHARGE_LOCK = false
var CHARGE_LOW = false
var LAZER_DURATION = 120
var standing
func _solved(place):
	match place:
		0:
			print("solved!")
func _ready() -> void:
	parent_parent = parent.get_parent()
	$EnemyArea/CollisionShape2D.disabled = false
func _attack():
	LAZER_DURATION = 120
	CHARGE_LOCK = true
	$Enemy7Laser.attacking = true
	CHARGE_LOW = true
func _physics_process(delta: float) -> void:
	if CHARGE_LOCK and stats.individual == 3:
		print("is shooting")
	if START:
		match stats.individual:
			1:
				print("placed")
				position = Vector2i(1016, -40)
				$Enemy7Laser._placement(0, 0, 0, -200)
			2:
				rotation_degrees = 180
				position = Vector2i(-248, -72)
				$Enemy7Laser._placement(0, 0, 0, -200)
				charge_type = "always"
			3:
				position = Vector2(-800, -24)
				$Enemy7Laser._placement(0, 0, 0, -120)
				charge_type = "always"
			4:
				position = Vector2(-816, -24)
				$Enemy7Laser._placement(0, 0, 0, -120)
				charge_type = "always"
			5:
				rotation_degrees = 90
				position = Vector2(487, -104)
				$Enemy7Laser._placement(0, 0, 0, -400)
				charge_type = "always"
			_:
				position = Vector2i(0, 0)
		START = false
	move_and_slide()
	standing = $GroundExistingChecker.get_overlapping_bodies()
	for body in standing:
		if not body.is_in_group("enemy7_cancel"):
			parent.reparent(body)
	if possess_health > 0:
		if hitstopped:
			hitstop_time -= 0.1
			if hitstop_time <= 0:
				hitstopped = false
				health -= queued_damage
				possess_health -= queued_possess_damage
				queued_damage = 0
				queued_possess_damage = 0
		if not hitstopped:
			if stunned:
				$EnemyArea.remove_from_group("damage")
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_crystal_stun.png")
				stun_time -= 0.1
				charge = 0
				if stun_time < 0:
					$EnemyArea.add_to_group("damage")
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_crystal.png")
					stunned = false
					stun_time = 0
		if not standing:
			if stats.individual != 5:
				velocity += get_gravity() * delta * 1.5
		if not stunned:
			$Enemy7Laser/Line2D._attack_change(true)
			if not CHARGE_LOCK:
				CHARGE += 1
			if CHARGE > 180 or charge_type == "always":
				if charge_type != "always":
					CHARGE = 0
				_attack()
		if position.y > 175:
			queue_free()
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
	if possess_health == -1:
		if not Autoloads.PLAYER_ATTACK:
			_attack_end()
		$Enemy7Laser/Line2D._attack_change(false)
		INVINCIBLE = true
		POSSESSED = true
		if Autoloads.PLAYER_POSSESS_STOP:
			_possess_stop()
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
func _possess_stop() -> void:
	stunned = true
	stun_time = 24
	$EnemyArea.add_to_group("damage")
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1

	health = 1
	$Sprite2D.visible = true
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
func _attack_end():
	CHARGE_LOW = false
	CHARGE_LOCK = false
	$Enemy7Laser.attacking = false
	CHARGE = 0
func _process(_delta: float) -> void:
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE_COUNT = false
			INVINCIBLE = false
			INVINCIBLE_COUNTER = 0
	if CHARGE_LOW and stats.individual != 2:
		LAZER_DURATION -= 1
		if LAZER_DURATION < 0:
			_attack_end()
	if direction == 1:
		$Sprite2D.flip_h = false
	if direction == -1:
		$Sprite2D.flip_h = true
	if Autoloads.POSSESS_AMOUNT > 1 and POSSESSED:
		_possess_stop()
	if health <= 0:
		queue_free()
	if possess_health == 0:
		_possess_start()
func _possess_start():
	$EnemyArea.remove_from_group("damage")
	CHARGE_LOW = false
	CHARGE_LOCK = false
	$Enemy7Laser.attacking = false
	CHARGE = 0
	parent.call_deferred("_possessed")
	Autoloads.POSSESS_ENEMY = self
	Autoloads.POSSESS_AMOUNT += 1
	Autoloads.player.stats = stats
	possess_health = -1
	Autoloads.PLAYER_POSSESSING = true
func _on_ground_existing_checker_body_exited(body: Node2D) -> void:
	if body.is_in_group("tile"):
		direction *= -1
func _stun_start(time):
	stunned = true
	stun_time = time
