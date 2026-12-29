extends Area2D
@onready var solved = false
func _puzzle_solved():
	if not solved:
		$Sprite2D.texture = load("res://assets/sprites/sword_hit_sprite.png")
		get_parent().call_deferred("_puzzle_solved")
		solved = true
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("sword"):
		_puzzle_solved()
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("sword"):
		_puzzle_solved()
