extends Node2D
@onready var parent_node: Node2D
func _summon(direction_projectile, possess_health, speed, parent, id):
	parent_node = parent
	if direction_projectile == 1:
		$CharacterBody2D/Sprite2D.flip_h = false
	else:
		$CharacterBody2D/Sprite2D.flip_h = true
	if possess_health < 0:
		$CharacterBody2D/Area2D.remove_from_group("damage")
		$CharacterBody2D/Area2D.add_to_group("player_damaging")
	$CharacterBody2D.direction = direction_projectile
	$CharacterBody2D.added_speed = speed
func _erase():
	queue_free()
