class_name enemy_boss extends enemy_base
signal defeat(defeat, knockback_direction)
@onready var defeated: bool = false
@onready var defeat_time: float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
