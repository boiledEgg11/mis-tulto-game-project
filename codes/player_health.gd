extends TextureProgressBar
@onready var queued_damage: float = 0
@onready var health_loss_value: float = 0
@onready var current_queued_pos: float = 0
@export var parent: Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _health_loss(loss_value):
	print(loss_value)
	$HeathLoss.value = loss_value * -1
	health_loss_value = (value - 10) * 8.1 
	$HeathLoss.texture_progress_offset.x = health_loss_value
	current_queued_pos = abs(health_loss_value / 8.1) + loss_value
	if value < current_queued_pos:
		print("changed!")
		$HeathLoss.value = value
