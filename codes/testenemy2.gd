extends enemy_normal
@export var attacking: bool = false
@export var charge: float = 0.0
@export var player_colliding: Node2D
@export var parent_parent: Node2D
@onready var possess_maintain: bool = false
@onready var possess_maintain_timer: float = 0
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
	"speed": 0,
	"jump": -275,
	"slide": 60,
	"damage_multiplier": -0.8,
	"hitbox": Vector2(15.5, 15.5),
	"air_speed": 100,
	"damage": 1,
	"extra_damage": 5,
	"sprite": "res://assets/placeholders/placeholder_enemy_bouncy.png",
	"ability_display": "Super Jump!",
	"ability": "Bouncer",
	"species": "Bouncer",
	"tag": []
}
func _ready() -> void:
	_initial_set($EnemyArea, $Sprite2D, "res://assets/placeholders/placeholder_enemy_bouncy.png", "res://assets/placeholders/placeholder_enemy_bouncy_stun.png")
	possessable = true
	health = 1
	possess_health = 1
	max_health = 1
	stats.merge(added_entry, true)
	$EnemyArea/CollisionShape2D.disabled = false
func _physics_process(delta: float) -> void:
	if START:
		match stats.individual:
			1:
				position = Vector2(250, 0)
			2:
				position = Vector2(-320, 70)
			_:
				position = Vector2i(0, 0)
		START = false
	move_and_slide()
	if possess_health > 0:
		if state == "stun_jump":
			$Sprite2D.texture = load("res://assets/placeholders/placeholder_enemy_bouncy.png")
			_stun_jump()
		if hitstopped:
			_hit_lag_management()
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		$Sprite2D.visible = true
		if stunned:
			_stun_management($EnemyArea, $Sprite2D, true, "res://assets/placeholders/placeholder_enemy_bouncy.png", "res://assets/placeholders/placeholder_enemy_bouncy_stun.png")
		if not hitstopped:
			if not stunned:
				if not state == "stun_jump":
					if not ground_exist:
						direction *= -1
						ground_exist = true
					_movement(1, 1)
					charge += 1
					velocity.x = move_toward(velocity.x, 0, 15)
					if charge > 30:
						charge = 0
						velocity.y = stats.jump
			_gravity(delta, 1.5)
		_physics_check($GroundExistingChecker)
	if possess_health == -1:
		INVINCIBLE = true
		POSSESSED = true
		$EnemyArea/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
func _on_left_collision_check_body_entered(_body: Node2D) -> void:
	if not stunned:
		direction *= -1
func _on_enemy_area_area_entered(area) -> void:
	print(area.name)
	_damage_management(area, 1.0, 1.0)
func _process(_delta: float) -> void:
	_process_full($Sprite2D, "res://assets/placeholders/placeholder_enemy_bouncy_stun.png", $LeftCollisionCheck, 8)
func _stun_start(time):
	stunned = true
	stun_time = time
