class_name slimy_big extends enemy_mini_boss
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@onready var defeated: bool = false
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
@onready var possess_time: float = 0
@onready var projectiles: Array[Node2D]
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
	_initial_set($EnemyArea, $Sprite2D, "res://assets/placeholders/placeholder_enemy_big.png", "res://assets/placeholders/placeholder_enemy_big_stun.png")
	health = 10
	possess_health = 1
	possessable = false
	max_health = 10
	stats.merge(added_entry)
	$EnemyArea/CollisionShape2D.disabled = false
func _defeat(area, sprite, stun_sprite_path: String, knockback):
	defeat_time = 24
	super(area, sprite, stun_sprite_path, knockback)
func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("5"):
		_attack()
	if START:
		match stats.individual:
			-2:
				Autoloads.tracked_health = self
		START = false
	move_and_slide()
	if possess_health > 0:
		if defeat_state == defeat.DEFEATED:
			defeat_time -= 0.1
			if defeat_time <= 0:
				parent.call_deferred("_erase")
			velocity.x = move_toward(velocity.x, 0, 10)
			velocity += get_gravity() * 1.5 * delta
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy_big.png", "res://assets/placeholders/placeholder_enemy_big_stun.png")
		if hitstopped:
			_hit_lag_management()
		if not stunned and not hitstopped:
			if not attacking or not charge_attack:
				cooldown += 0.1
				if cooldown > 24:
					charge_attack = true
					cooldown = 0
			if charge_attack and defeat_state != defeat.DEFEATED:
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
			if not (defeat_state == defeat.DEFEATED or attacking or drop or waiting or charge_attack ):
				_movement(0, 1)
				if is_on_floor():
					charge += 1
					velocity.x = 0
					if charge > 30:
						charge = 0
						velocity.y = -150
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if not (is_on_floor() or attacking or waiting):
			if drop:
				_gravity(delta, 2.5)
			else:
				_gravity(delta, 1.5)
	if possess_health == -1:
		global_position = Autoloads.player.global_position
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if $LeftCollisionCheck.area_entered:
			direction *= -1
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
func _on_enemy_area_area_entered(area:Node2D) -> void:
	_damage_management(area, 0.8, 1)
func _process(_delta: float) -> void:
	if defeat_state == defeat.DEFEATED:
		health = 0
	_process_full($Sprite2D, sprite_stun, $LeftCollisionCheck, 12)
func _possess_end(sprite):
	defeat_time = 24
	possess_health = 0.5
	possessable = true
	super(sprite)
func _on_ground_existing_checker_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		if defeat_state != defeat.DEFEATED:
			if not drop and not no_stomp:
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
	projectiles.append(attack_1)
	projectiles.append(attack_2)
	attack_1.global_position = global_position + Vector2(0, 6)
	attack_2.global_position = global_position + Vector2(0, 6)
	attack_1.call_deferred("_summon", -1, possess_health, speed, self, projectiles.find(attack_1))
	attack_2.call_deferred("_summon", 1, possess_health, speed, self, projectiles.find(attack_2))
func _stomp_attack(speed):
	var attack_1: Node2D = preload("res://scenes/projectile/enemy9_stomp.tscn").instantiate()
	var attack_2:Node2D = preload("res://scenes/projectile/enemy9_stomp.tscn").instantiate()
	Autoloads.center.add_child(attack_1)
	Autoloads.center.add_child(attack_2)
	projectiles.append(attack_1)
	projectiles.append(attack_2)
	attack_1.global_position = global_position + Vector2(0, 6)
	attack_2.global_position = global_position + Vector2(0, 6)
	attack_1.call_deferred("_summon", -1, possess_health, speed, self, projectiles.find(attack_1))
	attack_2.call_deferred("_summon", 1, possess_health, speed, self, projectiles.find(attack_2))
func _stomp_stop():
	no_stomp = true
func _stomp_start():
	no_stomp = false
func _stun_start(time):
	stunned = true
	stun_time = 48
	possessable = true
	possess_time = 48
