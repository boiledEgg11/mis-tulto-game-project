class_name dropper extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@onready var stun_jumping: bool = false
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
@export var added_entry: Dictionary = {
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
	_initial_set($EnemyArea, $Sprite2D, "res://assets/placeholders/placeholder_enemy_shoot.png", "res://assets/placeholders/placeholder_enemy_shoot_stun.png")
	health = 1
	possess_health = 1
	max_health = 1
	possessable = true
	stats.merge(added_entry)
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

		if state == "stun_jump":
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_shoot.png")
			_stun_jump()
		if hitstopped:
			_hit_lag_management()
		_physics_check($GroundExistingChecker)
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy_shoot.png", "res://assets/placeholders/placeholder_enemy_shoot_stun.png")
		if not hitstopped:
			if not stunned:
				if $RayCast2D.is_colliding():
					CHARGING = true
				if CHARGING:
					charge += 0.1
					if charge > 6:
						_charging()
						charge = 0
						CHARGING = false
				if not state == "stun_jump":
					if not is_on_floor():
						if position.y > initial_y:
							velocity.y = stats.jump / 4
					if not ground_exist:
						direction *= -1
						ground_exist = true
					if CHARGING:
						_movement(0.25, 0.25)
					else:
						_movement(1, 1)
			if stun_jumping:
				_gravity(delta, 1.0 / 3)
			else:
				_gravity(delta, 1.0 / 12)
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
	_damage_management(area, 1, 1)
func _process(_delta: float) -> void:
	_process_full($Sprite2D, "res://assets/placeholders/placeholder_enemy_shoot_stun.png", $LeftCollisionCheck, 8)
func _stun_start(time):
	stunned = true
	stun_time = time
