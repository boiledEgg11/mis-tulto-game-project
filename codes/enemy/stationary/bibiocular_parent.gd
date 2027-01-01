extends enemy_parent_base
@export var child_zoom_value: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	child.call("_set_zoom", child_zoom_value)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
