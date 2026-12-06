extends TextureProgressBar


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _ability_value(amount: float, setting:bool):
	if setting:
		value = amount
	else:
		value += amount
func _ability_label(label: String):
	$Label.text = label
