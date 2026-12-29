extends object_base
@export var treasure_id: int
func _ready() -> void:
	node_type = types.TREASURE
	if is_instance_valid(Autoloads.center):
		Autoloads.center.call_deferred("_type_set", node_type, self)
func _erase():
	print("treasure deletion")
	queue_free()
func _placement(placement):
	match placement:
		"treasure_1":
			position = Vector2i(232, 136)
		"treasure_2":
			position = Vector2(-1160,-72)
		"treasure_3":
			position = Vector2(-504 ,120)
		_:
			_erase()
	treasure_id = int(placement)
	if Autoloads.FOUND_TREASURE[treasure_id]:
		$HiddenStuff/Sprite2D.texture = load("res://assets/sprites/object_treasure_opened.png")
		$HiddenStuff.remove_from_group("treasure")
func _found(collider):
	Autoloads.FOUND_TREASURE[treasure_id] = true
	collider.get_parent().call_deferred("_open_text", 8, true)
	$HiddenStuff/Sprite2D.texture = load("res://assets/sprites/object_treasure_opened.png")
	$HiddenStuff.remove_from_group("treasure")
	collider.treasure_gettable = false
func _process(delta: float) -> void:
	if Autoloads.FOUND_TREASURE[treasure_id] and str($HiddenStuff/Sprite2D.get_texture()) != "res://assets/sprites/object_treasure_opened.png":
		$HiddenStuff/Sprite2D.texture = load("res://assets/sprites/object_treasure_opened.png")
		$HiddenStuff.remove_from_group("treasure")
