extends Node2D
@export var main_node: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _reset():
	main_node.call_deferred("_reset")
func _sprite_change(object, texture):
	match object:
		"Camera2D/BoxContainer":
			match texture:
				"visible":
					$Camera2D/Control/BoxContainer.visible = true
		"PlayerHealth":
			match texture:
				"low_health":
					$Camera2D/BoxContainer/PlayerHealth.texture_over = load("res://assets/sprites/health_bar_border_player_low.png")
					$Camera2D/BoxContainer/PlayerHealth.tint_progress = Color("ff4d44ff")
					$Camera2D/BoxContainer/PlayerHealth/HeathLoss.tint_progress = Color("ffb9b5")
				"middle_health":
					$Camera2D/BoxContainer/PlayerHealth.texture_over = load("res://assets/sprites/health_bar_border_player_medium.png")
					$Camera2D/BoxContainer/PlayerHealth.tint_progress = Color("f1ef00ff")
					$Camera2D/BoxContainer/PlayerHealth/HeathLoss.tint_progress = Color("ffec9cff")
				"high_health":
					$Camera2D/BoxContainer/PlayerHealth.texture_over = load("res://assets/sprites/health_bar_border_player.png")
					$Camera2D/BoxContainer/PlayerHealth.tint_progress = Color("a1fe00ff")
					$Camera2D/BoxContainer/PlayerHealth/HeathLoss.tint_progress = Color("dfffc4ff")
		"DashRecover":
			match texture:
				"max_dash":
					$Camera2D/BoxContainer/DashRecover.texture_over = load("res://assets/sprites/ability_bar_border_player_max.png")
					$Camera2D/BoxContainer/DashRecover.tint_progress = Color("ffd457")
				"charge_dash":
					$Camera2D/BoxContainer/DashRecover.texture_over = load("res://assets/sprites/ability_bar_border_player_charging.png")
					$Camera2D/BoxContainer/DashRecover.tint_progress = Color("ff923f")
				"normal":
					$Camera2D/BoxContainer/DashRecover.texture_over = load("res://assets/sprites/ability_bar_border_player.png")
					$Camera2D/BoxContainer/DashRecover.tint_progress = Color("816bfa")
