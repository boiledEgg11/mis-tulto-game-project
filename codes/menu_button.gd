extends TextureButton
@export var menu: Node
@export var menu_close: TextureButton
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_tree().paused:
		visible = false
	else:
		visible = true


func _on_pressed() -> void:
	menu.visible = true
	menu_close.visible = true
	menu.call_deferred("_appear")
	get_tree().paused = true
