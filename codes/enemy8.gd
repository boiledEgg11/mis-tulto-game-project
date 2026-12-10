class_name blade_shooter extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var parent_parent: Node2D
@onready var stun_jumping: bool = false
@export var default_stats: Dictionary = {
	"speed": 100,
	"jump": -400,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 100,
	"damage": 1,
	"extra_damage": 1,
	"sprite": "res://assets/placeholders/placeholder_enemy_sword.png",
	"ability_display": "Shoot swords",
	"ability": "BladeShooter",
	"species": "BladeShooter",
	"tag": []
}
@export var added_entry: Dictionary = {
	"speed": 80,
	"jump": -400,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 80,
	"damage": 1,
	"extra_damage": 1,
	"sprite": "res://assets/placeholders/placeholder_enemy_sword.png",
	"ability_display": "Shoot Swords!",
	"ability": "BladeShooter",
	"species": "BladeShooter",
	"tag": []
}
@export var projectile_cooldown = 0
@export var forced_direction = false
@export var collision_layers: Array
@export var projectile_released = false
@export var projectile_exist = false
@export var projectile_time = 0
@export var WALL_EXISTED = false
@export var projectile_amount = 0
@export var projectile_exists: Array = [false, false, false, false, false]
@export var projectile: Array = [preload("res://scenes/misc/empty.tscn").instantiate(), preload("res://scenes/misc/empty.tscn").instantiate(), preload("res://scenes/misc/empty.tscn").instantiate(), preload("res://scenes/misc/empty.tscn").instantiate(), preload("res://scenes/misc/empty.tscn").instantiate()]
func _ready() -> void:
	_initial_set($EnemyArea, $Sprite2D, "res://assets/placeholders/placeholder_enemy_sword.png", "res://assets/placeholders/placeholder_enemy_sword_stun.png")
	health = 1
	max_health = 1
	possess_health = 1
	possessable = true
	stats.merge(added_entry)
	parent_parent = parent.get_parent()
	$EnemyArea/CollisionShape2D.disabled = false
func _summon_projectile(summon_amount, attack_player: bool):
	print("summon!")
	print(summon_amount)
	for i in range(summon_amount):
		if not projectile_exists[i]:
			projectile_exist = true
			projectile_amount += 1
			projectile[i] = preload("res://scenes/projectile/enemy8_projectile.tscn").instantiate()
			projectile_exists[i] = true
			projectile[i].projectile_number = i
			$SpinManager.add_child(projectile[i])
			projectile[i].get_child(0).scale = Vector2(0.05, 0.05)
			projectile[i].get_child(0).position = Vector2(0, 0)
			projectile[i].attack_player = attack_player
			projectile[i].parent = self
			for l in range(0, i):
				projectile[l].rotation_degrees += 360 / summon_amount
	await get_tree().create_timer(0.2).timeout
	projectile_released = true
	if possess_health > 0:
		_enable_detect_collision()
func _projectile_erase(projectile_number):
	projectile[projectile_number]  = preload("res://scenes/misc/empty.tscn").instantiate()
	print(projectile_amount)
func _disable_collision_shape():
	$DetectionArea/CollisionShape2D.disabled = true
func _call_fly(position_target):
	call_deferred("_disable_collision_shape")
	projectile_cooldown = 0
	for child_projectile in $SpinManager.get_children(true):
		if position_target == null:
			child_projectile.call("_fly", null)
		else:
			child_projectile.call("_fly", position_target)
func _physics_process(delta: float) -> void:
	if START:
		match stats.individual:
			1:
				position = Vector2(-192, 0)
			2:
				position = Vector2(-504, -76)
			_:
				position = Vector2(0, 0)
		START = false
	if not hitstopped:
		for i in range(3):
			if is_instance_valid(projectile[i]):
				if projectile[i].get_child(0).scale < Vector2(1, 1):
					projectile[i].get_child(0).scale += Vector2(0.05, 0.05)
				if projectile[i].get_child(0).position.y > -50:
					projectile[i].get_child(0).position.y -= 2
		if not stunned:
			if Autoloads.player:
				if $DetectionArea.overlaps_body(Autoloads.player):
					_call_fly(null)
		$SpinManager.rotation_degrees += 3
	move_and_slide()
	if projectile_amount < 0:
		projectile_amount = 0
	if possess_health > 0:
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy_sword.png", "res://assets/placeholders/placeholder_enemy_sword_stun.png")
		if hitstopped:
			_hit_lag_management()
		if not hitstopped:
			if stun_jumping:
				if is_on_floor():
					charge += 0.1
				if not is_on_floor():
					charge = 0
				if charge > 0.5:
					charge = 0
					stun_jumping = false
			if not (stunned or stun_jumping):
				if  $DetectionArea/CollisionShape2D.disabled:
					_movement(0.75, 0.75)
				if not $DetectionArea/CollisionShape2D.disabled:
					_movement(1, 1)
				if not ground_exist:
					forced_direction = true
					direction *= -1
					ground_exist = true
					_forced_direction_fix()
				if projectile_amount < 3:
						_summon_projectile(3, true)
				if not forced_direction:
					if Autoloads.player and $DetectionArea/CollisionShape2D:
						if Autoloads.player.position.x > position.x:
							direction = -1
						if Autoloads.player.position.x < position.x:
							direction = 1
					if not $DetectionArea/CollisionShape2D.disabled and Autoloads.player:
						if Autoloads.player.position.x > position.x:
							direction = 1
						if Autoloads.player.position.x < position.x:
							direction = -1
			_gravity(delta, 1.5)
		_physics_check($GroundExistingChecker)
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
	if possess_health == -1:
		global_position = Autoloads.player.global_position
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if not (stunned or stun_jumping or forced_direction):
		if $LeftCollisionCheck.area_entered:
			direction *= -1
func _on_enemy_area_area_entered(area) -> void:
	_damage_management(area, 1, 1)
func _process(_delta: float) -> void:
	_process_full($Sprite2D, "res://assets/placeholders/placeholder_enemy_sword_stun.png", $LeftCollisionCheck, 8)
func _forced_direction_fix():
	await get_tree().create_timer(0.5).timeout
	forced_direction = false
func _on_ground_existing_checker_body_exited(body: Node2D) -> void:
	if body.is_in_group("tile"):
		ground_exist = false

func _on_detection_area_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if not stunned or not stun_jumping:
		if body.is_in_group("Autoloads.player"):
			_call_fly(null)
			Autoloads.player = body
func _enable_detect_collision():
	$DetectionArea/CollisionShape2D.disabled = false
func _on_ground_existing_checker_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		ground_exist = true
func _stun_start(time):
	stunned = true
	stun_time = time
