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
func _process_full(sprite: Sprite2D, stun_sprite_path: String, turn_check_area: Area2D, distance: float):
	if INVINCIBLE_COUNT:
		INVINCIBLE_COUNTER += 0.1
		if INVINCIBLE_COUNTER > 6:
			INVINCIBLE = false
			INVINCIBLE_COUNT = false
			INVINCIBLE_COUNTER = 0
	turn_check_area.position.x = distance * direction
	_basic_management(sprite)
	if Autoloads.POSSESS_AMOUNT != 1 and POSSESSED:
		_possess_end(sprite)
		Autoloads.player.velocity = Vector2(0, 0)
func _possess_end(sprite):
	POSSESSED = false
	state = "possess_released"
	stunned = true
	$AnimatedSprite2D.play("idle")
	stun_time = 12
	position = Vector2(0, 0)
	parent.global_position = global_position
	parent.call_deferred("reparent", Autoloads.current_map)
	Autoloads.PLAYER_POSSESS_STOP = false
	possess_health = 1
	velocity.y = -100
	velocity.x = 0
	health = 1
	_animation_update(animations.IDLE)
	INVINCIBLE = true
	INVINCIBLE_COUNT = true
	INVINCIBLE_COUNTER = 0
	Autoloads.player.call_deferred("_end_possess")
func _possess_start():
	state = "possessed"
	$AnimatedSprite2D.play("possess_start")
	parent.call_deferred("_possessed")
	Autoloads.POSSESS_AMOUNT += 1
	POSSESSED = true
	Autoloads.player.stats = stats
	Autoloads.POSSESS_ENEMY = self
	possess_health = -1
	Autoloads.PLAYER_POSSESSING = true
	parent.global_position = Autoloads.player.global_position
	position = Vector2(0, 0)
	velocity = Vector2(0, 0)
	parent.call_deferred("reparent", Autoloads.player)
func _process(delta: float) -> void:
	_process_full($Sprite2D, "", $TurnCheckArea, 0)
func _ready():
	health = 1
	max_health = 1
	possessable = true
	possess_health = 1
	stats.merge(added_entry)
	_initial_set($EnemyArea, $Sprite2D, "", "")
func _damage_reaction():
	pass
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
	if possess_health == -1:
		pass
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
