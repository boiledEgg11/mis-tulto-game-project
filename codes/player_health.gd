extends TextureProgressBar
@onready var queued_damage: float = 0
@onready var health_loss_value: float = 0
@onready var current_queued_pos: float = 0
@export var parent: Node2D
@onready var string = "current health is %s, and queued damage is %s."
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func _health_loss(loss_value):
	health_loss_value = abs(value - 10)
	$HeathLoss.texture_progress_offset.x = health_loss_value * -8.1
	current_queued_pos = health_loss_value + abs(loss_value)
	var show_health = string % [value, current_queued_pos]
	if (value <= abs(loss_value) and loss_value != 0):
		$HeathLoss.value = value
	else:
		if current_queued_pos == 10.0:
			$HeathLoss.value = 0
		else:
			$HeathLoss.value = loss_value * -1
func _health_value(amount: float, setting: bool):
	if setting:
		value = amount
	else:
		value += amount
