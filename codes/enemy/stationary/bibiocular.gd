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
		"sprite": "res://assets/placeholders/placeholder_enemy.png",
		"ability_display": "None",
		"ability": "Slimy",
		"species": "Slimy",
		"tag": ["no_recover_usage"]
	}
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
	_physics_full(delta, $Sprite2D, "", $GroundCheckArea, $DamagedArea)
