extends Control
@export var main_game_scene: Node
@onready var mode: int = 0
@onready var tip_timer: float = 0
@onready var random_num: RandomNumberGenerator
enum modes {
	LOAD_START,
	INGAME,
	LOAD_BETWEEN
}
func _load_finish():
	mode = modes.INGAME
	$PanelContainer.visible = false
	main_game_scene.visible = true
func _process(delta: float) -> void:
	match mode:
		modes.LOAD_START:
			tip_timer -= 0.1
			if tip_timer <= 0:
				_load_finish()
		modes.INGAME: 
			pass
		_:
			pass
