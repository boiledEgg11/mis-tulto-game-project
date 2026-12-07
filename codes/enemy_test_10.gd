extends CharacterBody2D
@export var direction: int = -1
@export var health: float = 20
@export var possess_health: float = 1
@export var START: bool = false
@export var INVINCIBLE: bool = false
@export var POSSESSED: bool = false
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent: Node2D
@export var parent_parent: Node2D
@onready var sprite: int = 0
@onready var defeated: bool = false
@export var ground_exist: bool = true
@export var defeat_time: float = 0
@onready var initial_position: Vector2
@export var cooldown: float = 0
@export var charge_attack: bool = false
@export var target_position: Vector2
@export var destination: Vector2
@onready var wait_time: float = 0
@onready var waiting: bool = false
@onready var no_stomp: bool = false
@onready var knockback: int = 0
@onready var move_lock: bool = false
@onready var return_position: Vector2
@onready var returning: bool = false
@onready var in_background: bool = false
@onready var background_return: bool = false
@onready var attack_charging: bool = false
@onready var spinner_moving: bool = false
@onready var random_value = RandomNumberGenerator.new()
@onready var projectile_cooldown: float = 0
@onready var stage: String = "idle"
@onready var shooting: bool = false
@onready var max_health: float = 20
@onready var low_health: bool = false
@onready var attack_count: int = 0
@onready var sprite_timer: float = 0
@onready var stunned: bool = false
@onready var stun_time: float = 0
@onready var sprite_change_counter: float = 0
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
func _ready() -> void:
	$EnemyArea/CollisionShape2D.disabled = false
func _background_attack():
	velocity = Vector2(0, 0)
	return_position = global_position
	move_lock = true
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, false)
	set_collision_layer_value(6, false)
	velocity.y = 100
func _background_reside():
	sprite_change_counter = 6
	print("changing sprite")
	$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting.png")
	scale = Vector2(0.5, 0.5)
	$EnemyArea/CollisionShape2D.disabled = true
	Autoloads.tile_move[3] = 0
	velocity = Vector2(0, 300)
	global_position = Vector2(312, -256)
	z_index = -2
	if not defeated:
		move_lock = false
		in_background =  true
		charge = 0
func _defeated_background_attack():
	sprite_change_counter = 6
	$EnemyArea/CollisionShape2D.disabled = true
	velocity = Vector2(0, 300)
	global_position = Vector2(312, -256)
	z_index = -2
func _end_background_reside():
	in_background = false
	velocity = Vector2(0, 100)
	background_return = true
	spinner_moving = false
func _end_background_attack():
	$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot.png")
	scale = Vector2(1, 1)
	$EnemyArea/CollisionShape2D.disabled = false
	z_index = 0
	in_background =  false
	returning = true
	move_lock = false
	velocity = Vector2(0, 0)
	global_position = return_position + Vector2(0, -256)
	velocity.y = 10
	charge = 0
	stage = "attack_end"
func _charge_attack():
	$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting_charge.png")
	attack_charging = true
func _movement_logic(delta):
	match stage:
		"attack_end":
			if is_on_floor():
				waiting = true
			if waiting:
				charge += 0.1

				if charge > 6:
					velocity.y = -300
					charge = 0
					stage = "move"
		"landing":
			velocity.x = move_toward(velocity.x, 0, 15)
			velocity.y = move_toward(velocity.y, -200, 15)
			charge += 0.1
			if charge > 3:
				print("landing!")
				charge = 0
				stage = "idle"
		"move":
			velocity.x = 195 * direction
			charge += 0.1
			if charge > 7:
				velocity.y = 100
				charge = 0
				stage = "landing"
			velocity.y = move_toward(velocity.y, 0, 25)
		"idle":
			if not is_on_floor():
				velocity += get_gravity() * delta * 1.5
			if is_on_floor():
				_stay_attack()
		"shooting":
			charge += 0.1
			projectile_cooldown += 0.1
			if projectile_cooldown > 2 and charge <= 10.5 and charge >= 4.5:
				var easy_projectile = preload("res://scenes/projectile/enemy10_easy_projectile.tscn").instantiate()
				owner.add_child.call_deferred(easy_projectile)
				var target_position = to_local(Vector2(Autoloads.player.global_position + Vector2(random_value.randf_range(-7, 7), random_value.randf_range(-7, 7))))
				if direction > 0:
						easy_projectile.call_deferred("_start", global_position, Vector2(abs(target_position.x), target_position.y))
				if direction < 0:
						easy_projectile.call_deferred("_start", global_position, Vector2(-abs(target_position.x), target_position.y))
				projectile_cooldown = 0
			if charge > 15:
				charge = 0
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot.png")
				if low_health:
					attack_count += 1
					if attack_count >= 3:
						print("attacking!")
						_background_attack()
						attack_count = 0
						stage = "attacking"
					else:
						stage = "attack_end"
				else:
					stage = "attack_end"
			if not is_on_floor():
				velocity += get_gravity() * delta * 1.5
func _landing():
	velocity.y = -200
func _stay_attack():
	velocity = Vector2(0, 0)
	_shooot_attack()
	initial_position = position
func _shooot_attack():
	charge = 0
	projectile_cooldown = 0
	if to_local(Autoloads.player.global_position) > position:
		direction = 1
	if to_local(Autoloads.player.global_position) < position:
		direction = -1
	$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_easy.png")
	stage = "shooting"
func _attack_end():
	_end_background_reside()
func _physics_process(delta: float) -> void:
	if not spinner_moving:
		Autoloads.tile_move[3] = 0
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
		if hitstopped:
			velocity = Vector2(0, 0)
			hitstop_time -= 0.1
			if hitstop_time <= 0:
				velocity = previous_velocity
				hitstopped = false
				health -= queued_damage
				possess_health -= queued_possess_damage
				queued_damage = 0
				queued_possess_damage = 0
				if Autoloads.tracked_health == self:
					Autoloads.enemy_health_bar.call_deferred("_queued_damage", 0)
				if health <= 10:
					if not low_health:
						_background_attack()
						stage = "attacking"
					low_health = true
				if health <= 0 and not defeated:
					defeated = true
					velocity = Vector2(0, 100)
					set_collision_mask_value(1, false)
					set_collision_mask_value(2, false)
					set_collision_layer_value(6, false)
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot.png")
					stage = "defeat"
					$EnemyArea.remove_from_group("damage")
		if not hitstopped:
			if $RayCast2D.is_colliding():
				if stage == "move":
					print("stopping") 
					direction *= -1
					stage = "landing"
					charge = 0
					velocity.x = 0
			if attack_charging:
				projectile_cooldown += 0.1
				cooldown += 0.1
				if projectile_cooldown >= 0.4 and cooldown < 12:
					projectile_cooldown = 0
					_projectile_summon()
				if cooldown > 18:
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting.png")
					_attack_end()
					cooldown = 0
					attack_charging = false
			if background_return:
				velocity.y = move_toward(velocity.y, -300, 12)
				if global_position.y < -300:
					background_return = false
					_end_background_attack()
			if move_lock:
				Autoloads.tile_move[3] = -3.5
				spinner_moving = true
			if returning:
				Autoloads.tile_move[3] = 2.5
				spinner_moving = true
			if in_background:
				if global_position.y > -58:
					velocity.y = move_toward(velocity.y, 0, 30)
				sprite_timer += 0.1
				if sprite_timer > sprite_change_counter and charge > 6:
					if not attack_charging:
						sprite_change_counter -= 0.4
						print(stage)
						if stage == "attacking":
							print("currently attacking")
							$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting_charge.png")
							stage = "attacking_2"
						else:
							if stage == "attacking_2":
								$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting.png")
								stage = "attacking"
							else:
								print(stage)
								stage = "attacking"
						sprite_timer = 0
				charge += 0.1
				if charge > 49:
					charge = 0
					cooldown = 0
					sprite_change_counter = 0
					_charge_attack()
			if returning:
				velocity.y = move_toward(velocity.y, 300, 12)
				if global_position.y > 0:
					move_lock = false
					spinner_moving = false
					returning = false
					set_collision_mask_value(1, true)
					set_collision_mask_value(2, true)
					set_collision_layer_value(6, true)
					Autoloads.tile_move[3] = 0
			if move_lock:
				velocity.y = move_toward(velocity.y, -300, 12)
				if global_position.y < -300:
					move_lock = false
					_background_reside()
		if defeated and not hitstopped:
			Autoloads.tile_move[3] = -2
			spinner_moving = true
			match stage:
				"defeat":
					velocity.y = move_toward(velocity.y, -300, 12)
					if global_position.y < -300:
						stage = "defeat_background"
						_defeated_background_attack()
						velocity = Vector2(0, 300)
						global_position = Vector2(312, -256)
						scale = Vector2(0.5, 0.5)
						z_index = -2
				"defeat_background":
					print(global_position)
					if global_position.y > -58:
						velocity.y = move_toward(velocity.y, 0, 30)
					sprite_timer += 0.1
					if sprite_timer > sprite_change_counter and charge > 6:
						if not attack_charging:
							sprite_change_counter -= 0.4
						if sprite == 0:
							print("currently attacking")
							$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting_charge.png")
							sprite = 1
						else:
							if sprite == 1:
								$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_targetting.png")
								sprite = 0
							else:
								print(stage)
								sprite = 0
						sprite_timer = 0
					charge += 0.1
					if charge > 49:
						charge = 0
						cooldown = 0
						sprite_change_counter = 0
						stage = "defeat_attack_fail"
						velocity = Vector2(random_value.randf_range(-10, 10), -150)
						$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_shoot_stun.png")
				"defeat_attack_fail":
					velocity += get_gravity() * delta * 0.75
					velocity.x = move_toward(velocity.x, 0, 30)
					if global_position.y > 100:
						Autoloads.tile_move[3] = 0
						if is_instance_valid(parent):
							parent.call_deferred("_erase")
						else:
							queue_free()
		if not (returning or move_lock or in_background or background_return or hitstopped):
			if position.y > 175:
				queue_free()
			POSSESSED = false
			if not (move_lock or defeated):
				_movement_logic(delta)
			$EnemyArea/CollisionShape2D.disabled = false
			$Sprite2D.visible = true
	if possess_health == -1:
		global_position = Autoloads.player.global_position
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
		if Autoloads.PLAYER_POSSESS_STOP:
			_possess_stop()
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if $LeftCollisionCheck.area_entered:
		if not (move_lock or returning or in_background or background_return):
			direction *= -1
func _on_enemy_area_area_entered(area:Node2D) -> void:
	if not INVINCIBLE:
		if not defeated:
			if not hitstopped:
				previous_velocity = velocity
			if area.is_in_group("player_attack"):
				if not hitstopped:
					queued_damage += area.get_meta("damage")
				hitstop_time = area.get_meta("hitstop_time")
				hitstopped = true
			if area.is_in_group("player_possess_attack"):
					if not hitstopped:
						queued_damage += area.get_meta("damage")
					hitstop_time = area.get_meta("hitstop_time")
					hitstopped = true
			if area.is_in_group("player_damaging"):
				health -= 1
		if area.global_position > global_position:
			knockback = -1
		else:
			knockback = 1
		if Autoloads.tracked_health == self:
			Autoloads.enemy_health_bar.call_deferred("_per_health_offset", 81 / max_health)
			Autoloads.enemy_health_bar.call_deferred("_queued_damage", queued_damage)
func _possess_stop() -> void:
	defeated = true
	POSSESSED = false
	global_position = Autoloads.player.global_position
	if is_instance_valid(parent):
		parent.global_position = global_position
		call_deferred("reparent", parent)
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	velocity.y = -100
	velocity.x = 0
	health = 1
	$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_big_stun.png")
	$Sprite2D.visible = true
	defeated = true
	$EnemyArea.remove_from_group("damage")
	await get_tree().create_timer(1).timeout
	INVINCIBLE = false
func _process(_delta: float) -> void:
	if defeated:
		pass
	if defeat_time > 24:
		if is_instance_valid(parent):
			parent.call_deferred("_erase")
		else:
			call_deferred("queue_free")
	$LeftCollisionCheck.position.x = 12 * direction
	$RayCast2D.target_position.x = 44 * direction
	if direction == 1:
		$Sprite2D.flip_h = false
	if direction == -1:
		$Sprite2D.flip_h = true
	if not Autoloads.PLAYER_POSSESSING and POSSESSED:
		_possess_stop()
	if Autoloads.POSSESS_AMOUNT > 1:
		_possess_stop()
	if Autoloads.POSSESS_AMOUNT > 1:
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
	Autoloads.PLAYER_POSSESSING = true
	velocity = Vector2(0, 0)
	defeated = false
	defeat_time = 0
	call_deferred("reparent", Autoloads.player)
func _on_ground_existing_checker_body_exited(body: Node2D) -> void:
	pass
func _on_ground_existing_checker_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		pass
func _projectile_summon():
	var projectile = preload("res://scenes/projectile/enemy10_projectile.tscn").instantiate()
	owner.add_child.call_deferred(projectile)
	projectile.call_deferred("_summoned", Vector2(0.1, 0.1), Vector2(random_value.randf_range(0.2, 0.5), random_value.randf_range(0.2, 0.5)), random_value.randf_range(0.75, 1.5), Vector2(random_value.randf_range(-144, 144), random_value.randf_range(-81, 81)), self)
func _stun_start(time):
	stunned = true
	stun_time = time
