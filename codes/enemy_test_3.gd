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
@export var parent_parent: Node2D
@onready var INVINCIBLE_COUNT: bool = false
@onready var INVINCIBLE_COUNTER: float = 0
@onready var stunned: bool = false
@onready var stun_time: float = 0
@onready var sprite_change: float = 0
@onready var current_sprite: String = "normal"
@onready var attack_sprite_duration: float = 0
@onready var attack_sprite_appear: bool = false
@onready var hitstopped: bool = false
@onready var hitstop_time: float = 0
@onready var previous_velocity: Vector2
@onready var queued_damage: float = 0
@onready var queued_possess_damage: float = 0
@export var default_stats: Dictionary = {
	"speed": 80,
	"jump": -350,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 80,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_explosion.png",
	"ability_display": "EXPLOSIVE",
	"ability": "Pyrofighto",
	"species": "Pyrofighto",
	"tag": ["charge"]
}
@export var stats: Dictionary = {
	"speed": 80,
	"jump": -350,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 80,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_explosion.png",
	"ability_display": "EXPLOSIVE",
	"ability": "Pyrofighto",
	"species": "Pyrofighto",
	"tag": ["charge"]
}
func _ready() -> void:
	parent_parent = get_parent().get_parent()
	$Area2D/Sprite2D.visible = false
	$EnemyArea/CollisionShape2D.disabled = false
func _charging():
	while attacking:
		await get_tree().create_timer(0.3).timeout
		if attacking:
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosive_charge.png")
		await get_tree().create_timer(0.3).timeout
		if attacking:
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
func _physics_process(delta: float) -> void:
	if START:
		match stats.individual:
			1:
				position = Vector2(250, 0)
			_:
				position = Vector2i(0, 0)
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
		if attacking and not hitstopped:
			sprite_change += 0.1
			charge += 0.1
			if sprite_change > 2:
				if current_sprite == "normal":
					$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosive_charge.png")
					current_sprite = "charge"
				else:
					if current_sprite == "charge":
						$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
						current_sprite = "normal"
				sprite_change = 0
			if charge > 12:
				attack_sprite_appear = true
				attack_sprite_duration = 1
				$Area2D.position = Vector2i(10 * direction, 0)
				velocity.x = 0
				charge = 0
				$Area2D/CollisionShape2D.disabled = false
				$Area2D/Sprite2D.visible = true
				attacking = false
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
				direction *= -1
		if attack_sprite_appear:
			attack_sprite_duration -= 0.1
			if attack_sprite_duration <= 0:
				attack_sprite_appear = false
				attack_sprite_duration = 0
				$Area2D/CollisionShape2D.disabled = true
				$Area2D/Sprite2D.visible = false
		if stunned:
			$EnemyArea.remove_from_group("damage")
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion_stun.png")
			stun_time -= 0.1
			attacking = false
			charge = 0
			velocity.x = move_toward(velocity.x, 0, 30)
			if stun_time < 0:
				velocity.y = -200
				$EnemyArea.add_to_group("damage")
				$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
				stunned = false
				stun_time = 0
		if not stunned and not hitstopped:
			if $player_detection.is_colliding():
				attacking = true
			if $RayCast2D.is_colliding():
				direction *= -1
			if direction == 1:
				$player_detection.rotation_degrees = 0 
				$player_detection.position = Vector2i(10, 0)
				$Sprite2D.flip_h = false
				$RayCast2D.rotation_degrees = 180
				$RayCast2D.position = Vector2i(-10, 0)
			if direction == -1:
				$player_detection.rotation_degrees = 180 
				$player_detection.position = Vector2i(-10, 0)
				$Sprite2D.flip_h = true
				$RayCast2D.rotation_degrees = 0
				$RayCast2D.position = Vector2i(10, 0)
			if not attacking:
				velocity.x = direction * stats.speed
			if attacking:
				velocity.x = direction * stats.speed / 2.5
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		var standing = $GroundExistingChecker.get_overlapping_bodies()
		for body in standing:
			if body.is_in_group("tile_move"):
				position += body.tile_move_value
		if position.y > 175:
			queue_free()
		POSSESSED = false
		if not is_on_floor() and not hitstopped:
				velocity += get_gravity() * delta * 1.5
	if possess_health == -1:
		$Area2D/CollisionShape2D.disabled = true
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if not attacking:
		direction = 1
	else:
		if is_on_floor():
			velocity.y = -300
func _on_right_collision_check_body_entered(_body: Node2D) -> void:
	if not attacking:
		direction = -1
	else:
		if is_on_floor():
			velocity.y = -300
func _on_enemy_area_area_entered(area: Node2D) -> void:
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
			if area.has_meta("parent"):
				if parent == self:
					hitstop_time = area.get_meta("hit_lag")
					hitstopped = true
					queued_damage += area.get_meta("damage")
			else:
				hitstop_time = area.get_meta("hit_lag")
				hitstopped = true
				queued_damage += area.get_meta("damage")
		velocity = Vector2(0, 0)
func _possess_stop() -> void:
	stunned = true
	stun_time = 24
	global_position = Autoloads.player.global_position
	call_deferred("reparent", parent)
	if is_instance_valid(parent):
		parent.global_position = global_position
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	velocity.y = -100
	velocity.x = 0
	health = 1
	$Sprite2D.visible = true
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
	if Autoloads.PLAYER_POSSESSING:
		Autoloads.player.call_deferred("_end_possess")
func _process(_delta: float) -> void:
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE_COUNT = false
			INVINCIBLE = false
			INVINCIBLE_COUNTER = 0
	if not is_instance_valid(parent):
		Autoloads.player.POSSESS_END = true
		queue_free()
	if INVINCIBLE:
		attacking = false
	if direction == 1:
		$player_detection.rotation_degrees = 0 
		$player_detection.position = Vector2i(10, 0)
		$Sprite2D.flip_h = false
		$RayCast2D.rotation_degrees = 180
		$RayCast2D.position = Vector2i(-20, 0)
	if direction == -1:
		$player_detection.rotation_degrees = 180 
		$player_detection.position = Vector2i(-10, 0)
		$Sprite2D.flip_h = true
		$RayCast2D.rotation_degrees = 0
		$RayCast2D.position = Vector2i(10, 0)
	if Autoloads.POSSESS_AMOUNT != 1 and POSSESSED:
		call_deferred("_possess_stop")
	if health <= 0:
		get_parent().call_deferred("_erase")
	if possess_health == 0:
		_possess_start()

func _on_player_detection_area_body_entered(body: Node2D) -> void:
	if not stunned:
		if body.global_position.x > global_position.x:
			direction = 1
		if body.global_position.x < global_position.x:
			direction = -1
		attacking = true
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
func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body.is_in_group("tile_breakable"):
		var tiles = body.get_coords_for_body_rid(body_rid)
		body.erase_cell(tiles)
func _stun_start(time):
	stunned = true
	stun_time = time
