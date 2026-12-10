class_name pyrofighto extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@onready var sprite_change: float = 0
enum sprite {
	NORMAL,
	CHARGE,
	STUN
}
@onready var current_sprite: int = 0
@onready var attack_sprite_duration: float = 0
@onready var attack_sprite_appear: bool = false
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
@export var added_entry: Dictionary = {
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
	_initial_set($EnemyArea, $Sprite2D,"res://assets/placeholders/placeholder_enemy_explosion.png", "res://assets/placeholders/placeholder_enemy_explosion_stun.png")
	health = 1
	possessable = true
	max_health = 1
	possess_health = 1
	stats.merge(added_entry, false)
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
		if state == "stun_jump":
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
			_stun_jump()
		if hitstopped:
			_hit_lag_management()
		_physics_check($GroundExistingChecker)
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy_explosion.png", "res://assets/placeholders/placeholder_enemy_explosion_stun.png")
		if not hitstopped:
			if not stunned:
				if not state == "stun_jump":
					if not ground_exist:
						direction *= -1
						ground_exist = true
					if attacking:
						_movement(0.25, 0.5)
					else:
						_movement(1, 1)
				if attacking:
					charge += 0.1
					sprite_change += 0.1
					if sprite_change > 1.5:
						sprite_change = 0
						if current_sprite == sprite.NORMAL:
							current_sprite = sprite.CHARGE
							$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosive_charge.png")
						elif current_sprite == sprite.CHARGE:
							current_sprite = sprite.NORMAL
							$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_explosion.png")
						else:
							current_sprite = sprite.NORMAL
					if charge > 12:
						sprite_change = 0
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
			_gravity(delta, 1.5)
		if attack_sprite_appear:
			attack_sprite_duration -= 0.1
			if attack_sprite_duration <= 0:
				attack_sprite_appear = false
				attack_sprite_duration = 0
				$Area2D/CollisionShape2D.disabled = true
				$Area2D/Sprite2D.visible = false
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
	_damage_management(area, 1.0, 1.0)
func _process(_delta: float) -> void:
	_process_full($Sprite2D, "res://assets/placeholders/placeholder_enemy_explosion_stun.png", $LeftCollisionCheck, 8)
func _on_player_detection_area_body_entered(body: Node2D) -> void:
	if not stunned:
		if body.global_position.x > global_position.x:
			direction = 1
		if body.global_position.x < global_position.x:
			direction = -1
		attacking = true
func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body.is_in_group("tile_breakable"):
		var tiles = body.get_coords_for_body_rid(body_rid)
		body.erase_cell(tiles)
func _stun_start(time):
	stunned = true
	stun_time = time
