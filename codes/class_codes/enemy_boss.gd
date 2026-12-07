class_name enemy_boss extends enemy_base
@onready var defeat_time: float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func _health_management():
	if defeat:
		defeat_time -= 0.1
		if defeat_time <= 0:
			parent.call_deferred("_erase")
func _process(delta: float) -> void:
	pass
