extends BoxContainer
@onready var max_health = 0
@onready var health = 0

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
	else:
		health = 0
		max_health = 0
		visible = false
func _process(delta: float) -> void:
	pass
