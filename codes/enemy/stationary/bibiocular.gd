class_name bibiocular extends enemy_stationary
@export var added_entry: Dictionary = {
		"speed": 0,
		"jump": 0,
		"slide": 500,
		"damage_multiplier": -0.8,
		"hitbox": Vector2(15.5, 15.5),
		"air_speed": 0,
		"damage": 1,
		"extra_damage": 5,
		"sprite": "",
		"ability_display": "Look Around",
		"ability": "Slimy",
		"species": "BiBiocular",
		"tag": ["no_recover_usage"]
	}
enum animations {
	IDLE,
	POSSESS_START,
	POSSESS_IDLE
}
@onready var current_animation: int
@onready var next_animation: int
func _ready():
	health = 1
	max_health = 1
	possessable = true
	possess_health = 1
	stats.merge(added_entry)
	_initial_set($Area2D, $Sprite2D, "", "")
func _damage_reaction():
	$AnimatedSprite2D.play("damaged")
func _physics_process(delta: float) -> void:
	if possess_health > 0:
		if hitstopped:
			_hit_lag_management()
		standing = $GroundCheckArea.get_overlapping_bodies()
		for body in standing:
			if body.is_in_group("tile_move"):
				position += body.tile_move_value
		POSSESSED = false
		$EnemyArea/CollisionShape2D.disabled = false
		if not hitstopped:
			_gravity(delta, 1.5)
func _animation_update(animation):
	match animation:
		animations.IDLE:
			current_animation = animations.IDLE
			$AnimatedSprite2D.play("idle")
		animations.POSSESS_START:
			current_animation = animations.POSSESS_START
			$AnimatedSprite2D.play("possess_start")
		animations.POSSESS_IDLE:
			current_animation = animations.POSSESS_IDLE
			$AnimatedSprite2D.play("idle_possessed")
