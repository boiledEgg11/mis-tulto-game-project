extends TextureProgressBar
@onready var queued_damage: float = 0
@onready var health_loss_value: float = 0
@onready var current_queued_pos: float = 0
@export var parent: Node2D
@export var player: Node2D
@onready var string = "current health is %s, and queued damage is %s."
@onready var health_down: bool = false
@onready var queued_damage_amount: float = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func _health_loss(loss_value):
	health_loss_value = abs(value - 10)
	current_queued_pos = health_loss_value + abs(loss_value)
	var show_health = string % [value, current_queued_pos]
	if loss_value == 0:
		queued_damage_amount = $HeathLoss.value
		if $HeathLoss.value > 0:
			health_down = true
		else:
			$HeathLoss.value = 0
	else:
		$HeathLoss.texture_progress_offset.x = health_loss_value * -8.1
		if (value <= abs(loss_value) and loss_value != 0):
			$HeathLoss.value = value
		else:
			if current_queued_pos == 10.0:
				$HeathLoss.value = 0
			else:
				$HeathLoss.value = loss_value * -1
func _physics_process(delta: float) -> void:
	if health_down:
		$HeathLoss.value -= queued_damage_amount / 5
		if $HeathLoss.value <= 0:
			$HeathLoss.texture_progress_offset.x = 0
			health_down = false
		else:
			$HeathLoss.texture_progress_offset.x -= (queued_damage_amount / 5) * 8.1
func _health_value(amount: float, setting: bool):
	if setting:
		value = amount
	else:
		value += amount
	if value <= 0:
		
		player.call_deferred("_death")
