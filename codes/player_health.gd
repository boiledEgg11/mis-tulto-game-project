extends TextureProgressBar
@onready var queued_damage: float = 0
@onready var health_loss_value: float = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$HeathLoss.texture_progress_offset.x = (value - 10) * 8.1
	if value < health_loss_value:
		pass
func _health_loss(loss_value):
	pass
