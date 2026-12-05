extends BoxContainer
@onready var max_health = 0
@onready var health = 0
@onready var defeated_texture: bool = false
@onready var health_loss_value: float
@onready var current_queued_pos: float
@onready var show_damage_string = "current health is %s, queued damage is %s, queued pos is %s, and the change is %s."
@onready var show_health: String
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Autoloads.enemy_health_bar = self
func _queued_damage(loss_value: float):
	health_loss_value = abs($EnemyHealthBar.value - max_health)
	$EnemyHealthBar/EnemyHealthLoss.texture_progress_offset.x = health_loss_value * (-81.0 / max_health) 
	current_queued_pos = health_loss_value + abs(loss_value)
	if ($EnemyHealthBar.value <= abs(loss_value) and loss_value != 0):
		$EnemyHealthBar/EnemyHealthLoss.value = $EnemyHealthBar.value
		show_health = show_damage_string % [$EnemyHealthBar.value, loss_value, current_queued_pos, "Limited"]
	else:
		if current_queued_pos >= max_health:
			print("number erased!")
			$EnemyHealthBar/EnemyHealthLoss.value = $EnemyHealthBar.value
			show_health = show_damage_string % [$EnemyHealthBar.value, loss_value, current_queued_pos, "Over Max"]
		else:
			$EnemyHealthBar/EnemyHealthLoss.value = loss_value
			show_health = show_damage_string % [$EnemyHealthBar.value, loss_value, current_queued_pos, "none"]
	print(show_health)
func _physics_process(delta: float) -> void:
	if is_instance_valid(Autoloads.tracked_health):
		if not visible:
			visible = true
		max_health = Autoloads.tracked_health.max_health
		$EnemyHealthBar.max_value = max_health
		$EnemyHealthBar/EnemyHealthLoss.max_value = max_health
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
