class_name map_change_door extends Node2D
@onready var player: CharacterBody2D
@onready var player_collision: bool
func _door_interact(map: String, position: int):
	print("map changed")
	player.map_changable = 60
	player.velocity = Vector2(0, 0)
	player.call("_change_map", map, position)
	player.velocity = Vector2(0, 0)
func _door_middle():
	pass
func _process(delta: float) -> void:
	if player_collision and Input.is_action_pressed("move_up") and player.map_changable == 0:
		_door_middle()
func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_collision = false
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_collision = true
		player = body
