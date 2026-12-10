class_name enemy_boss extends enemy_base
@onready var defeat_time: float = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func _health_management():
	if defeat_state == defeat.QUEUED:
		defeat_time -= 0.1
		if defeat_time <= 0:
			parent.call_deferred("_erase")
func _process(delta: float) -> void:
	pass
func _defeat(area, sprite, stun_sprite_path: String, knockback):
	sprite.texture = load(stun_sprite_path)
	velocity = Vector2(300 * knockback, -500)
	possessable = true
	area.remove_from_group("damage")
