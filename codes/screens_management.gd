extends CharacterBody2D
@onready var initial_position: Vector2
@onready var show_timer: float = 0
@export var camera: Camera2D
@export var parent_node: Node2D
@onready var load_file
@onready var death_screen_call: bool = false
func _ready() -> void:
	show_timer = false
	initial_position = camera.global_position
func _on_button_pressed() -> void:
	death_screen_call = false
	parent_node.call_deferred("_reset",load_file)
	$Control.visible = false
	Autoloads.PAUSE = false
	get_tree().paused = false
func _on_button_2_pressed() -> void:
	death_screen_call = false
	parent_node.get_parent().call_deferred("_on_home_return_pressed")
	$Control.visible = false
	get_tree().paused = false
func _physics_process(delta: float) -> void:
	if death_screen_call:
		show_timer -= 0.1
		if show_timer <= 0:
			Autoloads.player.hurt_animation = false
			Autoloads.player.global_position = Vector2(0, 0) 
			$Control.visible = true
			get_tree().paused = true
			death_screen_call = false
func _death(file):
	load_file = file
	show_timer = 6
	Autoloads.PAUSE = true
	death_screen_call = true
