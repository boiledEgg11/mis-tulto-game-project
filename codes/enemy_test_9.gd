extends CharacterBody2D
@export var direction: int = -1
@export var health: float = 10
@onready var max_health: float = 10
@export var possess_health: float = 1
@export var START: bool = false
@export var INVINCIBLE: bool = false
@export var POSSESSED: bool = false
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent: Node2D
@export var parent_parent: Node2D
@onready var INVINCIBLE_COUNT: bool = false
@onready var INVINCIBLE_COUNTER: float = 0
@onready var defeated: bool = false
@export var ground_exist: bool = true
@export var defeat_time: float = 0
@export var cooldown: float = 0
@export var charge_attack: bool = false
@export var target_position: Vector2
@export var destination: Vector2
@export var attack_time:float = 0.0
@onready var drop: bool = false
@onready var wait_time: float = 0
@onready var waiting: bool = false
@onready var after_wait: bool = false
@onready var no_stomp: bool = false
@onready var knockback: int = 0
@onready var stunned: bool = false
@onready var stun_time: float = 0
@onready var possessable: bool = false
@onready var possess_time: float = 0
@onready var hitstop_time: float = 0
@onready var hitstopped: bool = false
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
	"tag": ["no_recover_usage"]
}
@export var stats: Dictionary = {
	"speed": 75,
	"jump": -400,
	"slide": 60,
	"damage_multiplier": -0.6,
	"hitbox": Vector2(23.5, 23.5),
	"air_speed": 75,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_big.png",
	"ability_display": "JumpDrop!",
	"ability": "BigSlimy",
	"species": "BigSlimy",
	"tag": []
}
func _attack():
	after_wait = false
	target_position = global_position - Autoloads.player.global_position
	attacking = true
	velocity.x = target_position.x * -2
	velocity.y = -200
	print(velocity.y)
	cooldown = 0
func _ready() -> void:
	$EnemyArea/CollisionShape2D.disabled = false
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("5"):
		_attack()
	if START:
		match stats.individual:
			1:
				position = Vector2(98, 0)
			2:
				position = Vector2(-20, 0)
			3:
				position = Vector2i(-208, 24)
			-2:
				position = Vector2(0, 0)
				Autoloads.tracked_health = self
			_:
				position = Vector2i(0, 0)
		START = false
	move_and_slide()
	if possess_health > 0:
		if defeated and not stunned:
			velocity.x = move_toward(velocity.x, 0, 10)
			velocity += get_gravity() * 1.5 * delta
		if stunned:
			$EnemyArea.remove_from_group("damage")
			stun_time -= 0.1
			velocity.x = move_toward(velocity.x, 0, 30)
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_stun.png")
			if stun_time < 0:
				$EnemyArea.add_to_group("damage")
				stunned = false
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big.png")
		if hitstopped:
			velocity = Vector2(0, 0)
			hitstop_time -= 0.1
			if hitstop_time <= 0:
				health -= queued_damage
				possess_health -= queued_possess_damage
				velocity = previous_velocity
				hitstopped = false
				if defeated:
					defeat_time -= queued_damage * 6
				if health <= 0 and not defeated:
					defeated = true
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_stun.png")
					velocity = Vector2(300 * knockback, -500)
					$EnemyArea.remove_from_group("damage")
				queued_damage = 0
				queued_possess_damage = 0
				if Autoloads.tracked_health == self:
					Autoloads.enemy_health_bar.call_deferred("_queued_damage", 0)
		if not stunned and not hitstopped:
			if not attacking or not charge_attack:
				cooldown += 0.1
				if cooldown > 24:
					charge_attack = true
					cooldown = 0
			if charge_attack and not defeated:
				charge += 0.1
				if charge > 3:
					_attack()
					charge_attack = false
					charge = 0
			if wait_time > 0:
				wait_time -= 0.1
				if wait_time <= 0:
					waiting = false
					cooldown = 0
			if attacking:
				attack_time += 0.1
				if attack_time > 3 and not after_wait and not waiting:
					waiting = true
					wait_time = 0.7
					velocity = Vector2(0, 0)
					after_wait = true
				if attack_time > 3 and not waiting and wait_time <= 0:
					attacking = false
					attack_time = 0
					drop = true
					$EnemyArea.set_meta("knockback_multiplier", Vector2(0.25, -2))
					$EnemyArea.set_meta("hit_lag", 1)
					$EnemyArea.set_meta("damage", 2)
			if not (defeated or attacking or drop or waiting or charge_attack ):
				if not is_on_floor():
					velocity.x = direction * stats.air_speed * 1.5
				if is_on_floor():
					charge += 1
					velocity.x = 0
					if charge > 30:
						charge = 0
						velocity.y = -150
		if position.y > 175:
			queue_free()
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if not (is_on_floor() or attacking or waiting):
			if drop:
				velocity += get_gravity() * delta * 2.5
			else:
				velocity += get_gravity() * delta * 1.5
	if possess_health == -1:
		global_position = Autoloads.player.global_position
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if $LeftCollisionCheck.area_entered:
			direction *= -1
func _on_enemy_area_area_entered(area:Node2D) -> void:
	if not INVINCIBLE:
			if not hitstopped:
				previous_velocity = velocity
			if area.is_in_group("player_attack"):
				if not hitstopped:
					queued_damage += area.get_meta("damage") * 0.8
				hitstop_time = area.get_meta("hitstop_time")
				hitstopped = true
			if area.is_in_group("player_possess_attack"):
				print("hit!")
				if defeated or possessable or stunned:
					queued_possess_damage += area.get_meta("possess_damage")
					hitstop_time = area.get_meta("hitstop_time")
					hitstopped = true
				else:
					if not hitstopped:
						queued_damage += area.get_meta("damage") * 0.8 
					hitstop_time = area.get_meta("hitstop_time")
					hitstopped = true
			if area.is_in_group("player_damaging"):
				hitstop_time = area.get_meta("hit_lag")
				hitstopped = true
				queued_damage += area.get_meta("damage") * 0.5
			if Autoloads.tracked_health == self:
					Autoloads.enemy_health_bar.call_deferred("_per_health_offset", 81 / max_health)
					Autoloads.enemy_health_bar.call_deferred("_queued_damage", queued_damage)
			if area.global_position > global_position:
				knockback = -1
			else:
				knockback = 1
func _possess_stop() -> void:
	defeated = true
	stunned = true
	possessable = true
	POSSESSED = false
	global_position = Autoloads.player.global_position
	if is_instance_valid(parent):
		parent.global_position = global_position
		call_deferred("reparent", parent)
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	velocity.y = -100
	velocity.x = 0
	health = 0
	$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_stun.png")
	$Sprite2D.visible = true
	$EnemyArea.remove_from_group("damage")
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
	Autoloads.player.call_deferred("_end_possess")
func _process(_delta: float) -> void:
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE_COUNT = false
			INVINCIBLE = false
			INVINCIBLE_COUNTER = 0
	if defeated and not POSSESSED:
		defeat_time += 0.1
	if defeat_time > 24 and not POSSESSED:
		if Autoloads.tracked_health == self:
			Autoloads.tracked_health = null
		if is_instance_valid(parent):
			parent.call_deferred("_erase")
		else:
			call_deferred("queue_free")
	$LeftCollisionCheck.position.x = 12 * direction
	if direction == 1:
		$Sprite2D.flip_h = false
	if direction == -1:
		$Sprite2D.flip_h = true
	if Autoloads.POSSESS_AMOUNT != 1 and POSSESSED:
		_possess_stop()
	if possess_health == 0:
		_possess_start()
func _possess_start():
	if Autoloads.tracked_health == self:
		Autoloads.tracked_health = null
	get_parent().call_deferred("_possessed")
	Autoloads.POSSESS_AMOUNT += 1
	Autoloads.player.stats = stats
	possess_health = -1
	Autoloads.POSSESS_ENEMY = self
	Autoloads.PLAYER_POSSESSING = true
	velocity = Vector2(0, 0)
	defeated = false
	defeat_time = 0
	call_deferred("reparent", Autoloads.player)
func _on_ground_existing_checker_body_exited(body: Node2D) -> void:
	pass
func _on_ground_existing_checker_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		if not defeated and not drop and not no_stomp:
			call_deferred("_stomp_attack", velocity.x)
		if drop:
			drop = false
			$EnemyArea.set_meta("knockback_multiplier", Vector2(1, 1))
			$EnemyArea.set_meta("hit_lag", 0.3)
			$EnemyArea.set_meta("damage", 1)
			call_deferred("_huge_stomp", velocity.x)
			waiting = true
			wait_time = 5
func _huge_stomp(speed):
	var attack_1: Node2D = preload("res://scenes/projectile/enemy9_stomp_strong.tscn").instantiate()
	var attack_2:Node2D = preload("res://scenes/projectile/enemy9_stomp_strong.tscn").instantiate()
	Autoloads.center.add_child(attack_1)
	Autoloads.center.add_child(attack_2)
	attack_1.global_position = global_position + Vector2(0, 6)
	attack_2.global_position = global_position + Vector2(0, 6)
	attack_1.call_deferred("_summon", -1, possess_health, speed)
	attack_2.call_deferred("_summon", 1, possess_health, speed)
func _stomp_attack(speed):
	var attack_1: Node2D = preload("res://scenes/projectile/enemy9_stomp.tscn").instantiate()
	var attack_2:Node2D = preload("res://scenes/projectile/enemy9_stomp.tscn").instantiate()
	Autoloads.center.add_child(attack_1)
	Autoloads.center.add_child(attack_2)
	attack_1.global_position = global_position + Vector2(0, 6)
	attack_2.global_position = global_position + Vector2(0, 6)
	attack_1.call_deferred("_summon", -1, possess_health, speed)
	attack_2.call_deferred("_summon", 1, possess_health, speed)
func _stomp_stop():
	no_stomp = true
func _stomp_start():
	no_stomp = false
func _stun_start(time):
	stunned = true
	stun_time = 48
	possessable = true
	possess_time = 48
