extends CharacterBody2D
@onready var cooldown_finished: bool = false
@onready var initial_position: Vector2
@onready var bounced: bool = false
@onready var show_timer: float = 0
@export var camera: Camera2D
@export var parent_node: Node2D
@onready var load_file
@onready var bounces: float = 0
@onready var death_screen_call: bool = false
@onready var test_string: String = "current velocity is %s, initital pos is %s, and curren pos is %s"
@onready var test_result = test_string % [velocity, initial_position, global_position]
func _variable_set(parent, camera_node):
	camera = camera_node
	parent_node = parent
func _death_screen_reset():
	velocity = Vector2(0, 0)
	position = Vector2(0, -400)
	death_screen_call = false
	$Control.visible = false
	Autoloads.PAUSE = false
	$Control/VBoxContainer/RetryButton.disabled = true
	$Control/VBoxContainer/QuitButton.disabled = true
	get_tree().paused = false
func _death_screen_enable():
	$Control/VBoxContainer/RetryButton.disabled = false
	$Control/VBoxContainer/QuitButton.disabled = false
func _ready() -> void:
	show_timer = false
func _physics_process(delta: float) -> void:
	initial_position = camera.global_position
	move_and_slide()
	if death_screen_call:
		if not Autoloads.changed_options.defeat_screen:
			_on_retry_button_pressed()
		if not cooldown_finished:
			show_timer -= 0.1
			if show_timer <= 0:
				cooldown_finished = true
		if cooldown_finished:
			if velocity.y > 0:
				bounced = false
			velocity += get_gravity() * delta *  1.5
			if initial_position < global_position and not bounced:
				velocity.y = -500 / (7 - bounces)
				bounced = true
				bounces -= 1
			if bounces <= 0:
				bounced = false
				_death_screen_enable()
				velocity = Vector2(0, 0)
				Autoloads.player.hurt_animation = false
				Autoloads.player.global_position = Vector2(0, 0) 
				get_tree().paused = true
				death_screen_call = false
func _death(file):
	$Control.visible = true
	load_file = file
	show_timer = 5
	bounces = 6
	Autoloads.PAUSE = true
	death_screen_call = true
func _on_retry_button_pressed() -> void:
	parent_node.call_deferred("_reset",load_file)
	_death_screen_reset()
func _on_quit_button_pressed() -> void:
	parent_node.get_parent().call_deferred("_on_home_return_pressed")
	_death_screen_reset()
