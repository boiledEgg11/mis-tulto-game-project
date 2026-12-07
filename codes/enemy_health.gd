extends BoxContainer
@onready var max_health: float = 0
@onready var health = 0
@onready var defeated_texture: bool = false
@onready var health_loss_value: float
@onready var current_queued_pos: float
@onready var show_damage_string = "current health is %s, queued damage is %s, queued pos is %s, and the change is %s."
@onready var show_health: String
@onready var queued_health: float = 0
@onready var damage_health: float = 0
@onready var health_down: bool = false
@onready var health_rising: bool = false
@onready var health_rise_timer: float = 0
@onready var per_health_amount: float = 0
func _per_health_offset(amount):
	per_health_amount = amount
func _ready() -> void:
	Autoloads.enemy_health_bar = self
func _queued_damage(loss_value: float):
	health_loss_value = abs($EnemyHealthBar.value - max_health)
	current_queued_pos = health_loss_value + abs(loss_value)
	if loss_value == 0:
		if $EnemyHealthBar/EnemyHealthLoss.value > 0:
			health_down = true
			queued_health = $EnemyHealthBar/EnemyHealthLoss.value
		else:
			$EnemyHealthBar/EnemyHealthLoss.value = 0
	else:
		$EnemyHealthBar/EnemyHealthLoss.texture_progress_offset.x = health_loss_value * per_health_amount * -1
		if ($EnemyHealthBar.value <= abs(loss_value) and loss_value != 0):
			$EnemyHealthBar/EnemyHealthLoss.value = $EnemyHealthBar.value
			show_health = show_damage_string % [$EnemyHealthBar.value, loss_value, current_queued_pos, "Limited"]
		else:
			if current_queued_pos >= max_health:
				$EnemyHealthBar/EnemyHealthLoss.value = $EnemyHealthBar.value
				show_health = show_damage_string % [$EnemyHealthBar.value, loss_value, current_queued_pos, "Over Max"]
			else:
				$EnemyHealthBar/EnemyHealthLoss.value = loss_value
				show_health = show_damage_string % [$EnemyHealthBar.value, loss_value, current_queued_pos, "none"]
func _physics_process(delta: float) -> void:
	if is_instance_valid(Autoloads.tracked_health):
		if health_rising:
			_start_health()
		else:
			$EnemyHealthBar.value = Autoloads.tracked_health.health
		if health_down:
			$EnemyHealthBar/EnemyHealthLoss.value -= queued_health / 10
			if $EnemyHealthBar/EnemyHealthLoss.value <= 0:
				$EnemyHealthBar/EnemyHealthLoss.texture_progress_offset.x = 0
				health_down = false
			else:
				$EnemyHealthBar/EnemyHealthLoss.texture_progress_offset.x -= (queued_health / 10) * per_health_amount
				if $EnemyHealthBar/EnemyHealthLoss.texture_progress_offset.x - $EnemyHealthBar/EnemyHealthLoss.value * per_health_amount <= -81:
					$EnemyHealthBar/EnemyHealthLoss.texture_progress_offset.x = -81
					health_down = false
					$EnemyHealthBar/EnemyHealthLoss.value = 0
		if not visible:
			visible = true
		max_health = Autoloads.tracked_health.max_health
		$EnemyHealthBar.max_value = max_health
		health = Autoloads.tracked_health.health
		$EnemyHealthBar/EnemyHealthLoss.max_value = max_health
		if health == 0:
			if not defeated_texture:
				_defeat_texture()
		else:
			if defeated_texture:
				_normal_texture()
	else:
		health_rising = true
		if defeated_texture:
			_normal_texture()
		health = 0
		max_health = 0
		visible = false
func _process(delta: float) -> void:
	pass
func _start_health():
	if health_rise_timer < 8:
		health_rise_timer += 0.1
		$EnemyHealthBar.value = move_toward($EnemyHealthBar.value, Autoloads.tracked_health.health, max_health / 80)
	else:
		health_rise_timer = 0
		health_rising = false
func _defeat_texture():
	$EnemyHealthBar.texture_over = load("res://assets/sprites/health_bar_border_enemy_defeated.png")
	$EnemyHealthBar.tint_progress = Color("ba09d3")
	defeated_texture = true
func _normal_texture():
	$EnemyHealthBar.texture_over = load("res://assets/sprites/health_bar_border_enemy.png")
	$EnemyHealthBar.tint_progress = Color("e34afc")
	defeated_texture = false
