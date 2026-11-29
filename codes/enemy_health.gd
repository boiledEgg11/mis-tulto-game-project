extends BoxContainer
@onready var max_health = 0
@onready var health = 0
@onready var defeated_texture: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _physics_process(delta: float) -> void:
	if is_instance_valid(Autoloads.tracked_health):
		if not visible:
			visible = true
		max_health = Autoloads.tracked_health.max_health
		$EnemyHealthBar.max_value = max_health
		health = move_toward(health, Autoloads.tracked_health.health, max_health / 40)
		$EnemyHealthBar.value = health
		if health == 0:
			if not defeated_texture:
				_defeat_texture()
		else:
			if defeated_texture:
				_normal_texture()
	else:
		if defeated_texture:
			_normal_texture()
		health = 0
		max_health = 0
		visible = false
func _process(delta: float) -> void:
	pass
func _defeat_texture():
	$EnemyHealthBar.texture_over = load("res://assets/sprites/health_bar_border_enemy_defeated.png")
	$EnemyHealthBar.tint_progress = Color("ba09d3")
	defeated_texture = true
func _normal_texture():
	$EnemyHealthBar.texture_over = load("res://assets/sprites/health_bar_border_enemy.png")
	$EnemyHealthBar.tint_progress = Color("e34afc")
	defeated_texture = false
