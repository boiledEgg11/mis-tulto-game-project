class_name enemy6 extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@export var default_stats: Dictionary = {
	"speed": 15,
	"jump": -250,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 70,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_dash.png",
	"ability_display": "Dash to target!",
	"ability": "WhistleDasher",
	"species": "WhistleDasher",
	"tag": [""]
}
@export var added_entry: Dictionary = {
	"speed": 15,
	"jump": -250,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 70,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_dash.png",
	"ability_display": "Dash to target!",
	"ability": "WhistleDasher",
	"species": "WhistleDasher",
	"tag": [""]
}
@export var TARGET_POS: Vector2
@export var HAS_TARGET = 0
@onready var initial_y: float
func _ready() -> void:
	_initial_set($EnemyArea, $Sprite2D, "res://assets/placeholders/placeholder_enemy_dash.png", "res://assets/placeholders/placeholder_enemy_dash_stun.png")
	health = 1
	max_health = 1
	possessable = true
	possess_health = 1
	stats.merge(added_entry)
	$EnemyArea/CollisionShape2D.disabled = false
func _physics_process(delta: float) -> void:
	if START:
		match stats.individual:
			1:
				position = Vector2(0, 112)
				initial_y = 112
			_:
				position = Vector2i(0, 112)
		START = false
	move_and_slide()
	if possess_health > 0:
		if state == "stun_jump":
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_dash.png")
			_stun_jump()
		if hitstopped:
			_hit_lag_management()
		_physics_check($GroundExistingChecker)
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy_dash.png", "res://assets/placeholders/placeholder_enemy_dash_stun.png")
		if not hitstopped:
			if not stunned:
				if not state == "stun_jump":
					if not ground_exist:
						direction *= -1
						ground_exist = true
					if HAS_TARGET == 0:
						_movement(1, 1)
			if not stunned:
				if is_on_wall():
					direction *= -1
				if HAS_TARGET == 0:
					if global_position.y != initial_y:
						global_position.y = move_toward(global_position.y, initial_y, 15)
					velocity.x = direction * stats.air_speed
				if HAS_TARGET == 1:
					charge += 0.1
					if charge > 2.5:
						charge = 0
						HAS_TARGET = 2
						velocity = TARGET_POS.normalized() * -190
				if HAS_TARGET == 2:
					charge += 0.1
					if charge > 3:
						charge = 0
						initial_y = global_position.y
						HAS_TARGET = 0
						$SearchArea/CollisionShape2D.call_deferred("set_disabled", false)
	if possess_health == -1:
		$EnemyTestCollision.disabled = true
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(body: Node2D) -> void:
	if body.is_in_group("tile"):
		if not stunned:
			direction *= -1
func _process(_delta: float) -> void:
	_process_full($Sprite2D, "res://assets/placeholders/placeholder_enemy_dash_stun.png", $LeftCollisionCheck, 8)
func _on_search_area_body_shape_entered(_body_rid: RID, body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	if HAS_TARGET == 0:
		if body.global_position > global_position:
			direction = 1
		elif body.global_position < global_position:
			direction = -1
		charge = 0
		$SearchArea/CollisionShape2D.call_deferred("set_disabled", true)
		HAS_TARGET = 1
		velocity = Vector2(0, 0)
		TARGET_POS = global_position - body.global_position
func _on_enemy_area_area_entered(area: Area2D) -> void:
	_damage_management(area, 1, 1)
func _stun_start(time):
	stunned = true
	stun_time = time
