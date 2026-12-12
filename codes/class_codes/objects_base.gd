class_name object_base extends Node2D
enum types {
	ENEMY,
	RAID_ENEMY,
	TREASURE,
	SAVE
}
@export var node_type: int = types.ENEMY
func _get_type():
	return node_type
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
